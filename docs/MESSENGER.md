# Messenger & WebSocket — Übersicht

Stand: 05.12.2026 (Outbox, Phase A). Nachschlagewerk: Wie kommen Nachrichten rein und raus, wer besitzt die Verbindung, wo liegt was.
Die Verschlüsselung selbst steht in `docs/E2EE.md`, Login/Logout in `docs/AUTH.md`.

## Das Grundprinzip in einem Bild

Es gibt **zwei Wege** für Nachrichten und **eine** Stelle, aus der die UI liest.

```
        SERVER
   ┌───────────────┐                 ┌──────────────────────────┐
   │  REST-API     │ ── Nachsync ──▶ │                          │
   │  /messages/…  │  (bei Connect)  │   Drift-DB (lokal)       │
   ├───────────────┤                 │   Klartext, dedupliziert │ ──watch()──▶  UI
   │  WS-Gateway   │ ── live ──────▶ │   über client_msg_id     │   (Chatliste,
   │  /ws/chat     │  (_events-Band) │                          │    Chat-Screen)
   └───────────────┘                 └──────────────────────────┘
          ▲
          └── Senden: erst als pending in die DB (Outbox), dann über den WebSocket
```

**Merksätze:**
- **REST holt nach, WebSocket liefert live.** Bei jedem (Re)connect läuft zuerst der REST-Sync, erst danach geht der WebSocket auf.
- **Die UI liest nur aus der DB.** Sie hört nicht direkt auf den WebSocket. Alles, was ankommt, wird erst gespeichert, und die `watch()`-Streams der DB bauen die UI neu.
- **Doppelt ankommen ist egal.** Jede Nachricht trägt eine `client_msg_id` (UUID). Die Spalte ist `unique`, gespeichert wird mit `insertOrIgnore`. Lokales Echo, WS-Push und REST-Sync derselben Nachricht ergeben genau eine Zeile.
- **Der Server ist die Wahrheit** für Gruppen-Mitgliedschaften (Name, Bild, ob ich noch drin bin).
- **Nichts geht still verloren.** Eigene Nachrichten tragen einen `status` (`pending` → `sent` oder `failed`). Was ohne Verbindung geschrieben wird, bleibt `pending` und geht beim nächsten Connect raus (Abschnitt 5).

---

## 0. Wer besitzt was

| Was | Wo |
|---|---|
| App-weiter Besitzer der Verbindung | `lib/messenger/messenger_controller.dart` → `MessengerController` (ChangeNotifier in `SessionScope`, `main.dart`) |
| Service: Zustand + Gruppen-REST (static) | `messenger_api_service.dart` → `MessengerApiService` |
| Verbinden, Heartbeat, Reconnect | `messenger_api_service.connection.dart` → `connect`, `_doConnect`, `reconnect`, `disconnect`, `dispose`, `_handleDrop`, `_scheduleReconnect` |
| Empfangen speichern + REST-Nachsync | `messenger_api_service.sync.dart` → `_persistIncoming`, `_syncAll`, `_syncDmHistory`, `_syncGroupHistory` |
| Senden + Outbox | `messenger_api_service.send.dart` → `sendDirectMessage`/`_transmitDm`, `sendGroupMessage`/`_transmitGroup`, `_awaitGroupResponse`, `retryMessage`, `_flushOutbox` |
| Status-UI (Uhr, rotes „!“, Erneut senden/Löschen) | `chat_screen.dart` → `_TimeLabel`, `_withFailedMarker`, `_FailedMessageSheet`; `conversation.dart` → `retry`, `deleteFailed` |
| Logout-Warnung bei ungesendeten Nachrichten | `lib/settings/logout_unsent_dialog.dart`, aufgerufen in `settings_screen.dart` → `_handleLogout` |
| Ver-/Entschlüsseln | `messenger_api_service.crypto.dart` (siehe `docs/E2EE.md`) |
| Protokoll-Vokabular | `chat_event.dart` → `ChatEvent` (sealed) + `parseChatEvent` |
| Lokale Tabellen | `lib/local_data/tables.dart` → `DmChatHistory`, `GroupChatHistory`, `OpenChats`, `SyncMarkers` |
| Adressen | `lib/core/api_config.dart` → `baseUrl` (REST), `wsUrl` (Gateway) |

Der Service ist per `part` auf mehrere Dateien verteilt. Alle Parts sind **eine** Library und dürfen deshalb auf die privaten Felder in `messenger_api_service.dart` zugreifen.

---

## 1. Lebenszyklus der Verbindung

### Wer startet und stoppt

```
Login / Session-Restore (main.dart → _startMessenger)
        │  ProfileProvider.fetchUser() → userId
        ▼
MessengerController.init(db, userId)
        │  idempotent: gleicher User → nichts tun, anderer User → erst shutdown()
        │  addObserver(this)               → App-Lifecycle mithören
        │  _service = MessengerApiService(db, userId)
        │  _service.incoming.listen(...)   → EINMAL abonnieren reicht
        │  _service.connect()
        │  _checkOwnPublicKey() parallel   → E2EE-Abgleich (siehe E2EE.md)
        ▼
   … App läuft, Verbindung lebt die ganze Login-Session …
        ▼
Logout (forceLogoutStream in main.dart)
        │  MessengerController.shutdown()  → removeObserver, Abo weg, service.dispose()
        ▼
   erst DANACH db.clearDatabase()
```

Reihenfolge beim Logout ist wichtig: **erst Messenger stoppen, dann DB leeren.** Andersrum könnte eine eingehende Nachricht zwischen Leeren und Stoppen noch in die DB schreiben.

Der DB-Wipe löscht auch die Outbox. Deshalb fragt der **freiwillige** Logout (`_handleLogout`) vorher `countUnsentMessages()` ab (pending + failed, beide Tabellen). Ist die Zahl > 0, kommt statt des normalen Dialogs der Warn-Dialog `showLogoutUnsentDialog`. Dort ist „Abbrechen“ der Haupt-Button, „Trotzdem abmelden“ nur roter Text. Beim **Zwangs-Logout** (Refresh-Token tot, Sperre) gibt es nichts zu fragen: Ungesendetes geht dann verloren, das ist hingenommen. Ein Start **ohne Netz** ist dagegen kein Logout mehr. Er landet auf dem `NoConnectionScreen`, die DB und damit die Outbox bleiben erhalten (siehe `AUTH.md`).

### Das Förderband (`_events`)

```
 WebSocket #1 ──┐
 WebSocket #2 ──┼──▶  _events (StreamController.broadcast, lebt so lange wie der Service)
 WebSocket #3 ──┘          │
                           ├──▶ _enqueue → _persistIncoming   (im Konstruktor angehängt → DB)
                           ├──▶ MessengerController._handleEvent (nur Debug-Log)
                           └──▶ _awaitGroupResponse (kurzzeitig, pro Gruppen-Send, filtert auf client_msg_id)
```

Jede einzelne WebSocket-Verbindung kippt ihre geparsten Events auf **dasselbe** Band. Deshalb muss nach einem Reconnect niemand neu abonnieren. `disconnect()` schließt nur die Verbindung, `dispose()` schließt zusätzlich das Band.

### Die Persistenz-Kette (`_persistQueue`)

Das Band ruft seinen Listener für jedes Event sofort auf, auch wenn das vorige noch mitten in einem `await` steckt. Früher liefen deshalb zwei schnelle DMs eines Fremden **parallel** durch `_ensureDmOpenChat`: Beide sahen „kein Chat da“, beide legten eine Zeile an. Danach warf `getSingleOrNull` einen `StateError`, und Live-Empfang und Sync waren tot.

Heute hängt `_enqueue` jedes Event hinten an eine Future-Kette:

```
_persistQueue = _persistQueue
    .then((_) => _persistIncoming(e).timeout(30 s))   ← erst wenn das vorige fertig ist
    .catchError(log)                                   ← ohne das würde ein Fehler die Kette für immer töten
```

- **Nacheinander:** Events werden genau in Empfangsreihenfolge gespeichert, keine Duplikate, keine vertauschte Reihenfolge.
- **Timeout innen:** Die 30 s laufen erst, wenn das Event an der Reihe ist. Ein hängendes Event blockiert so nicht alle folgenden. (Das Timeout bricht die Arbeit nicht ab. Ein Nachzügler trifft dann auf `insertOrIgnore`.)
- Zweite Schutzschicht für Wege, die **nicht** durch die Kette laufen (Sync gegen Live, UI-Inserts): der Unique-Index auf `OpenChats` (Abschnitt 6).
- Test: `test/messenger_race_test.dart` (3 DMs direkt hintereinander → genau 1 Anfrage, 3 Nachrichten in Reihenfolge).

### `connect()` — Single-Flight

```
connect()
 ├─ _channel != null           → schon verbunden, fertig
 └─ _connectFuture ??= _doConnect()   → läuft schon ein Aufbau, hängen sich alle dran

_doConnect()
 1. _manuallyClosed = false
 2. await _syncAll()            ← REST-Nachsync (Abschnitt 3)
    wirft (offline, Server down) → _scheduleReconnect, WS bewusst NICHT öffnen
 3. abgebrochen? (disconnect() kam dazwischen) → raus
 4. Token lesen, IOWebSocketChannel.connect('$wsUrl/ws/chat?token=…', pingInterval: 20 s)
 5. stream.listen: JSON → parseChatEvent → _events.add
                   onDone / onError → _handleDrop
 6. unawaited(_flushOutbox(_channel))   ← Outbox leeren (Abschnitt 5)
```

Warum der Flush genau hier steht:
- **Nach dem Listen**, weil die Acks der wiederholten Nachrichten einen Zuhörer brauchen.
- **Nach dem Sync**, weil der Sync verlorene Acks schon heilt (Abschnitt 3). Was dort als gespeichert auftaucht, ist danach `sent` und wird nicht noch einmal geschickt.
- **Bei jedem erfolgreichen Connect**, nicht nur beim Login. Nach dem Login ist die DB ohnehin leer. Es gibt keine eigene WLAN- oder Connectivity-Prüfung: ein offener WebSocket ist der Beweis, dass wir online sind.

Warum bei Sync-Fehler kein WebSocket? Würde der WS trotzdem aufgehen, schöbe die erste Live-Nachricht den Marker über die nicht nachgeholte Lücke hinweg, und die verpassten Nachrichten kämen nie mehr. Früher fing niemand den Fehler, der Reconnect-Timer starb, und der Messenger blieb bis zum Logout offline.

Nebeneffekt von Schritt 2: Der Sync geht über `ApiClient`. Ist der Access-Token abgelaufen, wird er dort refresht. Der Token, der in Schritt 4 in die WS-URL wandert, ist deshalb frisch.

### Heartbeat, Abriss, Auto-Reconnect

| Situation | Was passiert |
|---|---|
| Verbindung still tot (Funkloch, OS kappt im Standby) | `dart:io` schickt alle **20 s** ein Ping. Bleibt das Pong aus, wird geschlossen → `_handleDrop` |
| `_handleDrop`, normal | `_scheduleReconnect`: Backoff **1, 2, 4, 8, 16 s**, gedeckelt bei 30 s. Jede empfangene Nachricht setzt den Zähler auf 0 |
| Sync in `_doConnect` scheitert (Flugmodus, oder ein Endpunkt antwortet nicht mit 200) | Log `[WS] Sync fehlgeschlagen`, `_scheduleReconnect` mit demselben Backoff. Kein WS, bis ein Sync klappt |
| `_handleDrop`, Close-Code **4003** (Account gesperrt) | **Kein** Reconnect. `ApiClient.checkSuspension()` macht einen REST-Call, der liefert das 403 mit Sperr-Details → Zwangs-Logout + Sperr-Screen (siehe `AUTH.md`) |
| `_handleDrop` nach `disconnect()` | `_manuallyClosed` ist true → nichts tun |
| App kommt in den Vordergrund (`resumed`) | `MessengerController.didChangeAppLifecycleState` → `reconnect()`: wartet einen laufenden Aufbau ab, dann `disconnect()` + `connect()`. Also **immer** frische Verbindung + Nachsync |

Den Close-Code liest `_handleDrop` **bevor** `_channel` genullt wird, danach wäre er weg.

---

## 2. Das Protokoll auf der Leitung

**Verbindung:** `wss://<gateway>/ws/chat?token=<access_token>`. Der Access-Token steht im Query-String, nicht im `Authorization`-Header.

### Client → Server

```json
{ "kind": "dm",    "to": <userId>,  "message": "v1:…", "client_msg_id": "<uuid>" }
{ "kind": "group", "to": <groupId>, "message": "g1:…", "key_version": <epoche>, "client_msg_id": "<uuid>" }
```

### Server → Client (`parseChatEvent`)

| `kind` | Dart-Klasse | Felder | Wer reagiert |
|---|---|---|---|
| `dm` | `IncomingDm` | `sender_id`, `message`, `created_at`, `client_msg_id` | `_persistIncoming` → DB |
| `group` | `InComingGroupChat` | + `group_chat_id`, `key_version` | `_persistIncoming` → DB |
| `ack` | `MessageAck` | `to`, `delivered_live`, `client_msg_id` | `_persistIncoming` → `sent`; `_awaitGroupResponse` beendet den Gruppen-Send |
| `rekey_required` | `GroupRekeyRequired` | `group_chat_id`, `client_msg_id` | Gruppen-Send → Rekey, nochmal senden |
| `key_outdated` | `GroupKeyOutdated` | `group_chat_id`, `current_version`, `client_msg_id` | Gruppen-Send → Key holen, nochmal senden |
| `error` | `ChatErrorEvent` | `detail`, `retryable`, `client_msg_id` | `_persistIncoming`: `retryable: false` → `failed`, `true` → bleibt `pending`. Gruppen-Send hört auf |
| unbekannt | `null` | — | ignoriert |

`ChatEvent` ist `sealed`. Ein `switch` darüber braucht kein `default`, ein neuer Event-Typ wird zum Compile-Fehler an jeder Stelle, die ihn vergisst.

**Vertrag zu `client_msg_id` in Antworten** (Backend `PROTOCOL.md` §4.3.1–4.3.3, §4.4, seit 26.11.2026 live):
- `ack`, `error`, `rekey_required` und `key_outdated` an den **Absender** tragen dessen `client_msg_id`. Sie kann `null` sein oder fehlen, beides wird gleich behandelt (`String?`).
- Zugeordnet wird **nur über die ID**, nie über die Reihenfolge. Eingehende `dm`/`group` tragen die ID des **anderen** Absenders und haben mit der eigenen Outbox nichts zu tun.
- Pro Client-Nachricht kommt genau **eine** Antwort, das Gateway arbeitet pro Verbindung strikt seriell. Bleibt sie aus (Verbindung weg), bleibt die Nachricht `pending`.
- `retryable: true` heißt vorübergehend (Rate-Limit, Backend nicht erreichbar). `false` heißt endgültig (blockiert, kein Mitglied, Gruppe weg, Speichern fehlgeschlagen).
- Formfehler (kaputtes JSON, `message` zu lang, unbekanntes Feld) kommen als `retryable: false` **ohne** ID und lassen sich deshalb nicht zuordnen. Das wären Client-Bugs, darum prüft der Client die Länge (1–4096 Zeichen **verschlüsselt**, `_maxWireLength`) vor dem Senden selbst.
- `protocol_version` bleibt 1, es sind nur optionale Felder dazugekommen.

### REST-Endpunkte des Messengers

| Endpunkt | Wofür |
|---|---|
| GET `/messages/?since=…&limit=…&skip=…` | alle DMs (beide Richtungen), global für alle Partner, seitenweise (Abschnitt 3) |
| GET `/messages/group/{id}?since=…&limit=…&skip=…` | Verlauf einer Gruppe, seitenweise |
| GET `/group_chat/my` | meine Gruppen (id, Name, Bild) → Discovery |
| GET `/group_chat/{id}/members` | Mitglieder + Rollen (Info-Sheet, Rekey) |
| POST `/group_chat/create`, `/join/{code}`, `/group_chat_join_code/{id}`, `/{id}/transfer/{user}`, `/{id}/picture` | Gruppe anlegen, beitreten, Code, übergeben, Bild |
| PATCH `/group_chat/{id}`, `/{id}/members/{user}/role` | umbenennen, Rolle setzen |
| DELETE `/group_chat/{id}`, `/leave/{id}`, `/kick/{id}/{user}` | löschen, verlassen, rauswerfen |
| `/keys/…` | Schlüssel, siehe `E2EE.md` |

Die Gruppen-Endpunkte sind `static` auf `MessengerApiService`, weil sie keinen Verbindungszustand brauchen. Rollen und Mitgliederwechsel kommen **nicht** per WebSocket. Wer aktuelle Rollen braucht, lädt die Mitgliederliste neu.

---

## 3. Nachsync über REST (`_syncAll`)

### SyncMarker

Tabelle `SyncMarkers` (Key → `lastSyncedAt`). Gemerkt wird das neueste **Server**-`created_at`, das wir pro Quelle gesehen haben:

| Key | Quelle |
|---|---|
| `dm` | ein globaler Marker für **alle** DMs (es gibt nur einen Endpunkt) |
| `group:<id>` | ein Marker pro Gruppe |

Kein Marker = alles holen (z.B. nach frischem Login, die DB wurde ja geleert).

### Ablauf

```
_syncAll()
 1. DMs:  Seite für Seite GET /messages/?since=<dm-Marker − 5 s>&limit=200&skip=…
          → pro Seite: erst entschlüsseln, dann in EINER Transaktion saveDm
          → Partner sammeln
          → nach der letzten Seite: je Partner OpenChat sicherstellen (Anfrage-Regel, s.u.)
          → dm-Marker = neuestes created_at
          → Antwort ≠ 200 → throw (siehe „Fehler“ unten)
 2. Discovery: GET /group_chat/my
          ├─ ok   → je Gruppe _upsertGroupFromServer (Name/Bild angleichen)
          │         → _pruneGroups: lokal bekannt, Server nicht mehr → samt Verlauf löschen
          └─ Fehler (null) → NICHTS löschen (ein Server-Schluckauf darf nicht alles abräumen)
 3. Je Gruppe in OpenChats: gleiche Seiten-Schleife auf /messages/group/{id}
          → 403/404 → nur diese Gruppe überspringen
          → sonst ≠ 200 → throw
          → nach der letzten Seite: Marker fortschreiben
```

### Paging: warum und wie

Der Server liefert pro Aufruf höchstens `limit` Nachrichten (Default 200, Maximum 500). Er sortiert absteigend, schneidet ab und dreht die Seite dann um. Ohne Schleife holte der Sync also nur die **neuesten** 200. Waren seit dem Marker mehr dazugekommen, fehlte die Mitte für immer, weil der Marker danach schon auf der neuesten stand. Beim DM-Endpunkt gilt das Limit **global über alle Partner**, das passiert also schneller, als man denkt.

So läuft die Schleife (`_syncPageSize = 200`):

```
skip = 0
while (true)
  GET …&limit=200&skip=<skip>          ← Seite 1 = die neuesten 200, Seite 2 = die 200 davor, …
  ≠ 200 → throw
  Phase 1: ganze Seite entschlüsseln   (ohne Transaktion)
  Phase 2: ganze Seite speichern       (eine _db.transaction)
  Seite kürzer als 200 → break         ← nichts Älteres mehr
  skip += Seitenlänge
OpenChats sicherstellen, Marker setzen ← erst NACH der letzten Seite
```

Die drei heiklen Stellen:

- **Marker erst ganz am Ende.** Bricht der Sync mitten in Seite 3 ab, bleibt der alte Marker stehen. Der nächste Sync holt dann alles noch einmal. Die doppelten Nachrichten fliegen beim Speichern raus (`client_msg_id` unique + `insertOrIgnore`). Würde der Marker schon nach Seite 1 auf die neueste springen, wären die Seiten 2 und 3 verloren.
- **Entschlüsseln außerhalb der Transaktion.** `_decryptDm`/`_decryptGroup` holen eventuell einen Schlüssel übers Netz. Liefe das innerhalb der Transaktion, wäre die DB so lange gesperrt, und der Live-Empfang müsste warten. Darum: erst die Seite in eine Liste im Speicher entschlüsseln, dann in einem Rutsch speichern.
- **Eine Transaktion pro Seite.** Drift-Streams feuern erst beim Commit. Das gibt einen UI-Rebuild pro Seite statt bis zu 400 (Speichern + Sync-Echo pro Nachricht).

Kommt während des Blätterns eine neue Nachricht beim Server an, verschiebt sie das Offset um eins. Dadurch wird eine Nachricht **doppelt** geholt, es fehlt aber keine. Doppelt ist dank Dedupe egal.

### Überlappung (`_syncOverlap = 5 s`)

Der Server stempelt `created_at` beim **Start** seiner Transaktion, sichtbar wird die Nachricht aber erst beim **Commit**. Eine langsame Transaktion kann also ein `created_at` haben, das **vor** einer schon gesehenen Nachricht liegt. Mit exklusivem `since` wäre sie für immer übersprungen. Darum fragt der Sync ab `Marker − 5 s` an. Was doppelt kommt, fliegt beim Speichern raus, und `updateSyncMarker` lässt den Marker nie zurückspringen.

Nachrichten **ohne** `client_msg_id` werden dabei nicht gesondert dedupliziert (sie hätten keinen Unique-Schlüssel). Bewusst so: Der Altbestand ohne ID ist auf dem Server gelöscht.

### Fehler

| Antwort | Was passiert | Warum |
|---|---|---|
| DM-Endpunkt ≠ 200 | `throw` → `_doConnect` öffnet den WS **nicht**, `_scheduleReconnect` | Früher stand dort ein stilles `return`. Dann ging der WS trotzdem auf, und die erste Live-Nachricht schob den Marker über die Lücke. |
| Gruppe 403 / 404 | nur diese Gruppe überspringen | Nicht mehr Mitglied oder Gruppe gelöscht. Aufräumen macht `_pruneGroups` beim nächsten Sync. Ein `throw` hielte sonst den ganzen Messenger offline. |
| Gruppe sonst ≠ 200 | `throw` wie bei DMs | |

**Der Sync heilt die Outbox.** Taucht im Verlauf eine **eigene** Nachricht mit `client_msg_id` auf, setzt der Sync sie per `markMessageStatus` auf `sent`, auch von `failed` aus. Das ist nötig, weil `saveDm`/`saveGroupMessage` mit `insertOrIgnore` speichern: Das Echo der eigenen pending-Zeile würde sonst ignoriert, und der Status bliebe hängen. Es deckt zwei Fälle ab:
- Die Nachricht wurde gespeichert, aber das Ack ging mit der Verbindung verloren.
- Wie oben, und beim Retry kam dann `error retryable: false` (inzwischen blockiert oder rausgeworfen). Die Nachricht stünde als `failed` da, obwohl sie längst angekommen ist.

Die lokale `createdAt` der eigenen Nachricht bleibt dabei stehen (bewusst, keine Serverzeit), damit sie im Chat nicht springt.

Ohne Schritt 2 wäre die Gruppenschleife nach einem frischen Login leer. DMs brauchen keine Discovery, ihre Partner stehen direkt in `/messages/`.

`fetchMyGroups` gibt bei Fehler bewusst `null` zurück und **keine** leere Liste. Eine leere Liste würde `_pruneGroups` als „du bist in keiner Gruppe mehr“ lesen.

### Live-Nachrichten und der Marker

`_persistIncoming` schreibt bei jeder Live-Nachricht nur den Marker fort, macht aber **keinen** REST-Call. Sonst würde der nächste Reconnect-Sync alles Live-Empfangene noch einmal holen. Lücken deckt der Sync beim nächsten (Re)connect ab.

---

## 4. Empfangen (`_persistIncoming`)

| Event | Was passiert |
|---|---|
| `IncomingDm` | `_ensureDmOpenChat(sender, pending: true)` → entschlüsseln → `saveDm` → Marker `dm` |
| `InComingGroupChat` | `_ensureGroupOpenChat(id)` (Fallback-Name „Gruppe <id>“, echter Name kommt mit dem nächsten Discovery-Sync) → entschlüsseln → `saveGroupMessage` → Marker `group:<id>` |
| `MessageAck` mit ID | eigene Nachricht → `sent` (`_markOwn` setzt in **beiden** Tabellen, weil das Ack nicht sagt, ob DM oder Gruppe) |
| `ChatErrorEvent` mit ID, `retryable: false` | eigene Nachricht → `failed` |
| alles andere | nicht speichern, ist nur Feedback für den Sende-Flow |

Die Status-Auswertung steht **zentral** hier und nicht im Sende-Code. So erwischt sie auch Antworten, die erst eintreffen, nachdem `_transmit*` längst fertig ist (DM wartet gar nicht, Gruppe hat ein Timeout).

### Chat-Anfragen (`OpenChats.isPending`)

- **Live:** Entsteht durch eine eingehende DM eine **neue** Chatlisten-Zeile, ist das ein Erstkontakt durch einen Fremden → `isPending = true`. Bestehende Zeilen werden nie umgeflaggt, einmal angenommen bleibt angenommen.
- **Nach Re-Login** (DB leer, der Server kennt kein „angenommen“): Habe ich dem Partner jemals selbst geschrieben → angenommen, sonst Anfrage.
- Selbst gestartete Chats (User-Suche, Gruppen-Beitritt) sind nie pending.
- **Selbst senden nimmt an.** `sendDirectMessage` setzt direkt nach dem pending-Speichern `isPending = false`, also **bevor** übertragen wird. Wer antwortet, hat angenommen, auch wenn die Nachricht noch in der Outbox hängt oder `failed` wird. Das gilt zentral für jeden Sendeweg (Chat, Share-Sheet). Retry und Flush gehen direkt an `_transmitDm`, da ist die Anfrage schon beim ersten Versuch angenommen worden. Die User-Suche (`_startPrivateChat`) nimmt schon beim **Öffnen** an.

---

## 5. Senden

### Die Outbox: Status statt eigener Tabelle

Es gibt **keine** eigene Outbox-Tabelle. Die Nachricht steht sowieso im Verlauf, und die UI braucht den Status direkt an der Bubble. Deshalb haben `DmChatHistory` und `GroupChatHistory` eine Spalte `status` (Schema v13, Default `sent`):

```
                ┌──── ack (_persistIncoming) ──────────────▶  sent
                │     Sync sieht eigene client_msg_id ─────▶  sent   (auch von failed aus)
  pending ──────┤
  (Uhr)         ├──── endgültiger Fehler ──────────────────▶  failed (rotes „!“)
                │                                                │
                └──── kein Netz / Timeout / retryable ──┐        │ „Erneut senden“
                      → bleibt pending,                 │        ▼
                        _flushOutbox beim nächsten ◀────┘     pending (gleiche ID)
                        Connect
```

**Grundregel: erst speichern, dann senden.** Die Nachricht steht als `pending` in der DB, bevor irgendetwas übers Netz geht. Was danach schiefgeht, kann sie nicht mehr verschlucken.

| Ergebnis | Status | Beispiele |
|---|---|---|
| Ack | `sent` | normaler Versand, Duplikat beim Server (Retry) |
| endgültig | `failed` | Partner hat keinen Key (404), eigener Key fehlt, verschlüsselt > 4096 Zeichen, `error retryable: false`, Rekey klappt nicht, 4 Anläufe ohne Ack |
| vorübergehend | bleibt `pending` | kein `_channel`, Exception beim Key-Abruf (offline, 5xx, 429), Timeout, `error retryable: true` |

`KeyService.fetchPartnerPublicKey` unterscheidet deshalb: 200 → Key, **404** → `null` (= hat wirklich keinen, `failed`), alles andere → Exception (= vorübergehend, `pending`).

### DM (`sendDirectMessage` → `_transmitDm`)

```
sendDirectMessage
1. client_msg_id = UUID v4
2. KLARTEXT als pending speichern (saveDm, created_at = jetzt)
3. offene Anfrage zu diesem Partner annehmen (UPDATE nur wo isPending = true,
   sonst würde die Chatliste bei jeder Nachricht neu bauen)
4. _transmitDm

_transmitDm                                     (auch von Retry und Flush benutzt)
1. Partner-Pubkey holen (Cache → Server)        404 → failed   wirft → pending
2. eigenen Secret Key laden                     fehlt → failed (kein Klartext-Fallback!)
3. crypto_box → "v1:…"                          > 4096 → failed
4. _channel?.sink.add({kind: dm, …})            kein Channel → No-op, bleibt pending
```

`_transmitDm` wartet **nicht** auf das Ack. Das kommt irgendwann übers Band, und `_persistIncoming` setzt dann `sent`.

### Gruppe (`sendGroupMessage` → `_transmitGroup`) — mit Antwort-Schleife

```
sendGroupMessage
1. client_msg_id = UUID v4
2. KLARTEXT als pending speichern (saveGroupMessage)
3. _transmitGroup

_transmitGroup, bis zu 4 Anläufe:
   a. Epoche bestimmen: lokal → vom Server holen → notfalls selbst rekeyen   (keine → failed)
   b. verschlüsseln → "g1:…"                                                  (> 4096 → failed)
   c. kein _channel → return (bleibt pending; sonst 10 s Warten ins Leere)
   d. Antwort-Listener scharf schalten (VOR dem Senden, sonst Race), dann senden
   e. Antwort zu GENAU dieser client_msg_id (Timeout 10 s):
        ack             → fertig (sent setzt _persistIncoming)
        rekey_required  → _performRekey, nochmal          (klappt nicht → failed)
        key_outdated    → aktuellen Key holen, nochmal
        error           → aufhören (Status setzt _persistIncoming)
        Timeout         → aufhören, bleibt pending
   4 Anläufe ohne Ack (Rekey-Pingpong) → failed
```

Alle Anläufe nutzen **dieselbe** `client_msg_id`. Kommt die Nachricht doppelt beim Server oder im Sync an, bleibt es trotzdem eine Zeile.

### Retry: immer mit derselben `client_msg_id`

Der Server hat einen Unique-Index auf `(sender_id, client_msg_id)`. Kommt eine Nachricht ein zweites Mal, speichert er sie nicht neu, antwortet aber trotzdem mit `ack` (`delivered_live = 0`, kein zweiter Push). Deshalb darf jeder Retry gefahrlos wiederholen. Das gilt auch nach `rekey_required`/`key_outdated`: neu verschlüsseln, gleiche ID.

**Automatisch: `_flushOutbox(channel)`**, am Ende jedes erfolgreichen `_doConnect` (siehe Abschnitt 1):

```
1. await channel.ready
2. Schnappschuss: getPendingDms + getPendingGroupMessages (eigene, mit ID, älteste zuerst)
3. erst alle DMs, dann alle Gruppen → _transmitDm / _transmitGroup, nacheinander
   vor JEDER Nachricht: identical(_channel, channel)? sonst aufhören
4. äußeres try/catch (Pflicht, weil unawaited: sonst unbehandelter Fehler)
```

- Der Lauf gehört zu **genau einer** Verbindung. Bricht sie ab, übernimmt der Flush des nächsten Connects.
- Ein eigenes Single-Flight (`_flushFuture`) gibt es bewusst nicht. `connect()` ist schon Single-Flight, also gibt es einen Flush pro Channel. Ein gemeinsames Future hätte einem neuen Channel den Lauf des alten zurückgegeben, und dieser Lauf bricht ab, sobald sein Channel weg ist.
- `failed` wird **nicht** automatisch wiederholt. Endgültig heißt endgültig, bis der User es selbst anstößt.

**Von Hand: `retryMessage({isGroup, clientMsgId})`** über „Erneut senden“ am roten „!“:

```
1. Zeile laden: nur weiter, wenn sie (noch) failed ist  ← der Sync könnte sie inzwischen auf sent gehoben haben
2. → pending (die Uhr erscheint sofort)
3. _transmitDm / _transmitGroup mit der gespeicherten ID
```

**Löschen:** `deleteFailedMessage` löscht nur Zeilen mit `status == failed` (Guard in der WHERE-Klausel). Eine pending-Nachricht, die vielleicht gerade rausgeht, lässt sich so nicht wegwerfen.

### Was der User sieht (`chat_screen.dart`)

| Status | Anzeige |
|---|---|
| `sent` | nichts Extra (Normalfall) |
| `pending` | Uhr-Icon neben der Zeit (Text-Bubble, Post-Card, Invite-Card) |
| `failed` | Bubble halb durchsichtig + rotes „!“ **außerhalb** der Bubble. Tippen öffnet ein Sheet mit „Erneut senden“ / „Löschen“ |

---

## 6. Lokale Daten

| Tabelle | Inhalt |
|---|---|
| `DmChatHistory` | DMs im **Klartext**, `clientMsgId` unique (nullable, alte Nachrichten haben keine), `status` (`pending`/`sent`/`failed`, textEnum, Default `sent`, Schema v13) |
| `GroupChatHistory` | Gruppennachrichten im Klartext, `clientMsgId` unique, `status` wie oben |
| `OpenChats` | Chatliste: `id` (User- bzw. Gruppen-ID), `isGroupChat`, Name, Avatar, `isPending`. **Unique-Index `open_chats_peer` auf `(id, isGroupChat)`** (Schema v12), alle Inserts mit `insertOrIgnore` |
| `SyncMarkers` | `dm` / `group:<id>` → neuestes `created_at` |

- Die DB ist vom Android-/iOS-Auto-Backup ausgeschlossen und wird bei **jedem** Logout und Login komplett geleert (`clearDatabase`).
- `removeGroupLocally` löscht Chat, Verlauf und Marker einer Gruppe in einer Transaktion (Prune, Verlassen, Löschen).
- Die v12-Migration räumt vor dem Index alte Duplikate weg („besserer Zwilling“ bleibt: angenommen vor Anfrage, sonst die ältere Zeile). Nötig, weil Tester-Builds den Race-Bug schon hatten.
- Die v13-Migration fügt nur `status` hinzu. Alte Zeilen bekommen den Default `sent`.
- Nur der eigene Sendeweg setzt jemals `pending` oder `failed`. Eingehende Nachrichten bleiben auf dem Default. Deshalb braucht `countUnsentMessages()` (Logout-Warnung) keinen Absender-Filter.
- Ohne `clientMsgId` kein Retry: `getPending*` filtert darauf, weil der Server ein Duplikat sonst nicht erkennen könnte.
- **DB prüfen:** Der Database Inspector von Android Studio sieht die Drift-DB nicht (eigene sqlite3-Lib). Stattdessen per `adb exec-out run-as <package> cat app_flutter/ranked.sqlite > kopie.sqlite` ziehen und lokal abfragen. Die Kopie enthält Klartext-Chats, also danach löschen.

---

## Die Regeln, die alles zusammenhalten

1. **Nur der `MessengerController` besitzt den Service.** Screens holen ihn über `context.read<MessengerController>().service`, sie bauen nie selbst eine Verbindung.
2. **Ein Band, ein Abo.** `_events` überlebt alle Reconnects. Wer einen neuen Listener braucht, hängt sich an `incoming` und baut keinen zweiten WebSocket.
3. **Erst Sync, dann Live, dann Outbox.** `_doConnect` holt per REST nach und öffnet erst danach den WebSocket. Scheitert der Sync, bleibt der WebSocket zu. Der Outbox-Flush kommt als Letztes, damit der Sync verlorene Acks vorher heilen kann. (Achtung bei Phase B Paging: Die Reihenfolge Sync/Live dreht sich dort, der Flush muss trotzdem **nach** dem Sync bleiben.)
4. **Nie ohne Server-Antwort löschen.** Fehler ≠ leere Liste (`fetchMyGroups`).
5. **Gewollt geschlossen heißt still.** `_manuallyClosed` blockt jeden Auto-Reconnect, und 4003 setzt es ebenfalls.
6. **Speichern nacheinander.** Live-Events gehen nur über `_enqueue` in die DB, nie direkt an `_persistIncoming`.
7. **Erst speichern, dann senden.** Jede eigene Nachricht steht als `pending` in der DB, bevor sie übers Netz geht. Retries benutzen immer die alte `client_msg_id`.
8. **Antworten nur über die ID zuordnen.** Ack und Error werden über `client_msg_id` zugeordnet, nie über die Reihenfolge oder die Gruppen-ID. Den Status setzt zentral `_persistIncoming`, nicht der Sende-Code.

---

## Bekannte Grenzen & offene Punkte

| # | Punkt | Schwere | Plan |
|---|---|---|---|
| 1 | ~~DM ohne Verbindung geht still verloren.~~ | — | **Gelöst** (Outbox, Phase A, 12/2026): `pending` + `_flushOutbox` beim Connect, DM-Ack wird ausgewertet. |
| 2 | ~~Gruppen-Send scheitert ohne Fehlermarkierung.~~ | — | **Gelöst** (Outbox): `failed` + rotes „!“ + Erneut senden/Löschen. |
| 3 | Mögliche Lücke beim Connect: Kommt eine Nachricht beim Server an, **nachdem** `_syncAll` fertig ist, aber **bevor** der WebSocket offen ist, wird sie weder live noch per Sync geliefert. Die nächste Live-Nachricht schiebt den Marker darüber hinweg. | niedrig | Geprüft (12/2026): Das Gateway liefert beim Connect **nichts** nach (Redis Pub/Sub). Lösung in Phase B2: erst WS öffnen, dann syncen, Live schreibt keinen Marker mehr. |
| 4 | ~~`_awaitGroupResponse` ordnet Antworten nur per Gruppen-ID zu.~~ | — | **Gelöst:** Das Backend schickt `client_msg_id` in allen Antworten zurück, `_awaitGroupResponse` filtert darauf. |
| 5 | Der Access-Token steht in der WS-URL (Query-String) und kann so in Server-/Proxy-Logs landen. | bekannt | Hingenommen. Er ist kurzlebig (~30 min). |
| 6 | Bei jedem `resumed` gibt es einen kompletten Reconnect + Sync, auch wenn die Verbindung noch gesund war. | niedrig | Bewusst so: einfach und robust. Optimieren nur bei spürbarer Last. |
| 7 | Rollen, Mitgliederwechsel und Gruppenname kommen nicht per WebSocket, erst mit dem nächsten Sync bzw. beim Öffnen des Info-Sheets. | bekannt | Backend-Wunsch: WS-Events dafür. |
| 8 | Fotos im Chat gibt es noch nicht. | — | Geplant als verschlüsselter Blob-Upload + Pointer-Nachricht (nicht Base64 über WS), wartet auf Backend-Media-Endpoint. |
| 9 | Kein Ungelesen-Marker pro Chat. | — | Später über `lastReadAt`. |
| 10 | **Kein Senden im Hintergrund.** Die Outbox leert sich nur, solange die App läuft und verbunden ist. Wer offline schreibt und die App schließt, schickt erst beim nächsten Öffnen. | bekannt | Bewusst so. WorkManager/BGTask wären zu aufwendig für den Nutzen. |
| 11 | `error retryable: true` (Rate-Limit, Backend weg) wird nicht sofort wiederholt, sondern erst beim nächsten Connect. Bei einer stabilen Verbindung kann das dauern (nächster Drop oder `resumed`). | niedrig | Bei Bedarf eigenen Retry-Timer mit Backoff. |
| 12 | **Zwangs-Logout löscht die Outbox ohne Rückfrage** (DB-Wipe). Nur der freiwillige Logout warnt. | bekannt | Hingenommen: Beim Zwangs-Logout gibt es keinen Moment zum Fragen. |
| 13 | Alte Nachrichten ohne `client_msg_id` können nie wiederholt werden (kein Dedup beim Server). | niedrig | Betrifft nur Altbestand. Beim Altlasten-Schnitt vor dem Launch `client_msg_id` zur Pflicht machen. |

## Glossar

- **WebSocket (WS):** dauerhaft offene Verbindung, über die der Server von sich aus Nachrichten schicken kann.
- **Gateway:** eigener Server-Dienst (`wsUrl`), der die WebSockets hält. Die REST-API läuft getrennt davon (`baseUrl`).
- **Förderband (`_events`):** der Broadcast-Stream, auf den alle Verbindungen nacheinander ihre Events legen.
- **Single-Flight:** Läuft eine Operation schon, bekommen weitere Aufrufer dasselbe Future statt eines zweiten Durchlaufs (`connect`, auch `ApiClient._refreshOnce`).
- **Backoff:** Wartezeit zwischen Reconnect-Versuchen, die sich jedes Mal verdoppelt, damit ein toter Server nicht im Sekundentakt bestürmt wird.
- **Heartbeat / Ping-Pong:** regelmäßiges „bist du noch da?“, um eine still gestorbene Verbindung zu erkennen.
- **SyncMarker:** „bis hierhin habe ich schon alles“, das neueste bekannte `created_at` pro Quelle.
- **`client_msg_id`:** UUID, die der Absender erzeugt. Sie macht Speichern idempotent: dieselbe Nachricht ergibt nie zwei Zeilen.
- **Outbox:** alle eigenen Nachrichten mit `status = pending`, also gespeichert, aber noch nicht vom Server bestätigt. Keine eigene Tabelle, sondern ein Filter auf den Verlauf.
- **Ack (Acknowledgement):** Bestätigung des Servers: „gespeichert“. Erst danach ist eine Nachricht `sent`.
- **Flush:** die Outbox auf einen Schlag abarbeiten, hier bei jedem erfolgreichen Connect.
- **Idempotent:** Mehrfach ausführen ergibt dasselbe wie einmal. Retries mit gleicher `client_msg_id` sind idempotent, weil der Server Duplikate erkennt.
- **`retryable`:** Flag im `error`. `true` heißt später nochmal versuchen, `false` heißt endgültig.
- **Discovery:** „In welchen Gruppen bin ich?“ vom Server holen (`/group_chat/my`), damit der Sync weiß, was er nachholen muss.
- **Prune:** lokal löschen, was es auf dem Server nicht mehr gibt.
- **Persistenz-Kette (`_persistQueue`):** Future-Kette, an die jedes Live-Event hinten angehängt wird, damit sie strikt nacheinander gespeichert werden.
- **Race (Wettlauf):** Zwei Abläufe greifen gleichzeitig auf dieselben Daten zu, das Ergebnis hängt davon ab, wer zuerst fertig ist. Klassiker: beide prüfen „gibt's noch nicht“, beide legen an.
