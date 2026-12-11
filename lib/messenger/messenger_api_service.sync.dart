// =============================================================================
//  Persistenz & REST-Nachsync
// =============================================================================
//  Zwei Wege, wie Nachrichten in die lokale DB kommen:
//   1. Live ueber den WebSocket  -> _persistIncoming (haengt am _events-Band).
//   2. Nachsync ueber REST        -> _syncAll / _syncDmHistory / _syncGroupHistory,
//      gesteuert ueber "SyncMarker" (letztes bekanntes created_at je Quelle).
// =============================================================================
part of 'messenger_api_service.dart';

extension MessengerSync on MessengerApiService {
  // Reagiert auf JEDES eingehende Live-Event. Nur DMs und Gruppen-Nachrichten
  // landen in der DB; Acks/Rekey/Outdated/Error sind nur Feedback fuer den
  // Sende-Flow und werden hier ignoriert.
  Future<void> _persistIncoming(ChatEvent event) async {
    switch (event) {
      case IncomingDm dm:
        // Muss hier eine neue Chatlisten-Zeile entstehen, ist das ein
        // Erstkontakt durch einen Fremden -> Chat-Anfrage. Existiert der
        // Chat schon, ist pending wirkungslos (ensure aendert nichts).
        await _ensureDmOpenChat(dm.senderId, pending: true);
        final plaintext = await _decryptDm(dm.message, dm.senderId);
        await _db.saveDm(
          senderId: dm.senderId,
          recipientId: _myUserId,
          message: plaintext,
          createdAt: dm.createdAt,
          clientMsgId: dm.clientMsgId,
        );
        // KEIN Marker hier: Eine Live-Nachricht weiss nicht, ob davor etwas
        // fehlt. Den Marker ("bis hier lueckenlos") schreibt nur der REST-Sync
        // nach seiner letzten Seite. Preis: der naechste Sync holt Live-
        // Empfangenes nochmal, das sortiert er vor dem Entschluesseln aus.
      case InComingGroupChat g:
        await _ensureGroupOpenChat(g.groupChatId);
        final plaintext = await _decryptGroup(
          g.message,
          g.groupChatId,
          g.keyVersion,
        );
        await _db.saveGroupMessage(
          senderId: g.senderId,
          groupChatId: g.groupChatId,
          message: plaintext,
          createdAt: g.createdAt,
          clientMsgId: g.clientMsgId,
        );
        // Wie bei DMs: kein Marker im Live-Pfad.
      case MessageAck(:final clientMsgId?):          // ? = nur wenn nicht null
        await _markOwn(clientMsgId, MessageStatus.sent);
      case ChatErrorEvent(:final clientMsgId?, retryable: false):
        await _markOwn(clientMsgId, MessageStatus.failed);
      // Auffang fuer den Rest (sonst meckert Dart: sealed -> alle Faelle
      // abdecken): Ack/Error OHNE ID (nicht zuordenbar), Error mit
      // retryable: true (bleibt pending), Rekey/Outdated (steuert
      // _transmitGroup) -> nichts tun.
      case MessageAck _:
      case ChatErrorEvent _:
      case GroupRekeyRequired _:
      case GroupKeyOutdated _:
        break;
    }
  }

  // Ack/Error sagen nicht, ob DM oder Gruppe (`to` kann beides sein) ->
  // in beiden Tabellen per client_msg_id setzen. Die UUID stammt von uns,
  // es passt hoechstens eine Zeile.
  Future<void> _markOwn(String clientMsgId, MessageStatus status) async {
    await _db.markMessageStatus(
      isGroup: false,
      clientMsgId: clientMsgId,
      status: status,
    );
    await _db.markMessageStatus(
      isGroup: true,
      clientMsgId: clientMsgId,
      status: status,
    );
  }

  // Legt einen OpenChat-Eintrag für einen DM-Partner an, falls noch keiner existiert.
  // Holt Username/Avatar per API; bei Fehler bleibt der Fallback "User $id".
  // pending: true = Chat entsteht durch die Erstnachricht eines Fremden ->
  // landet als Anfrage in der Chatliste. Bestehende Zeilen werden NIE
  // umgeflaggt — einmal angenommen bleibt angenommen.
  Future<void> _ensureDmOpenChat(int peerId, {bool pending = false}) async {
    final existing =
        await (_db.select(_db.openChats)
              ..where((t) => t.id.equals(peerId) & t.isGroupChat.equals(false)))
            .getSingleOrNull();
    if (existing != null) return;

    String username = 'User $peerId';
    String? avatarUrl;
    try {
      final user = await UserApiService.getUser(peerId);
      if (user['username'] is String) username = user['username'] as String;
      if (user['profile_picture_url'] is String) {
        avatarUrl = user['profile_picture_url'] as String;
      }
    } catch (_) {
      // Fallback bleibt
    }

    // Das SELECT oben ist nur der schnelle Weg (spart getUser pro Nachricht).
    // Zwischen SELECT und INSERT kann ein paralleler Aufruf (zweites Live-Event,
    // Sync) die Zeile schon angelegt haben -> der Unique-Index open_chats_peer
    // wuerde werfen. insertOrIgnore: "gibt's schon" = Ziel erreicht, kein Fehler.
    await _db
        .into(_db.openChats)
        .insert(
          OpenChatsCompanion.insert(
            id: peerId,
            isGroupChat: false,
            username: Value(username),
            avatarUrl: Value(avatarUrl),
            isPending: Value(pending),
          ),
          mode: InsertMode.insertOrIgnore,
        );
  }

  // Legt einen OpenChat-Eintrag fuer eine Gruppe an, falls noch keiner existiert.
  // name/avatarUrl kommen aus dem Discovery-Endpoint /group_chat/my; fehlen sie
  // (z.B. beim Live-Pfad ueber den WebSocket), greift der Fallback "Gruppe $id".
  Future<void> _ensureGroupOpenChat(
    int groupChatId, {
    String? name,
    String? avatarUrl,
  }) async {
    final existing =
        await (_db.select(_db.openChats)..where(
              (t) => t.id.equals(groupChatId) & t.isGroupChat.equals(true),
            ))
            .getSingleOrNull();
    if (existing != null) return;

    await _db
        .into(_db.openChats)
        .insert(
          OpenChatsCompanion.insert(
            id: groupChatId,
            isGroupChat: true,
            username: Value(name ?? 'Gruppe $groupChatId'),
            avatarUrl: Value(avatarUrl),
          ),
          // Siehe _ensureDmOpenChat: Race zwischen SELECT und INSERT abfangen.
          mode: InsertMode.insertOrIgnore,
        );
  }

  // Discovery-Variante von _ensureGroupOpenChat: die Daten kommen hier von
  // /group_chat/my, der Server ist also die Wahrheit -> bestehende Eintraege
  // werden angeglichen (z.B. neues Gruppenbild, das ein anderes Mitglied
  // hochgeladen hat).
  // Bewusst getrennt von _ensureGroupOpenChat: der WS-Pfad ruft das nur mit
  // der ID auf, dort heisst null "unbekannt" — hier heisst null "kein Bild".
  Future<void> _upsertGroupFromServer(
    ({int id, String? name, String? avatarUrl}) g,
  ) async {
    final existing =
        await (_db.select(_db.openChats)..where(
              (t) => t.id.equals(g.id) & t.isGroupChat.equals(true),
            ))
            .getSingleOrNull();
    if (existing == null) {
      await _ensureGroupOpenChat(g.id, name: g.name, avatarUrl: g.avatarUrl);
      return;
    }

    final name = g.name ?? 'Gruppe ${g.id}';
    // Nur schreiben, wenn sich wirklich was geaendert hat: jedes write feuert
    // die watch()-Streams und damit einen Rebuild der Chatliste.
    if (existing.username == name && existing.avatarUrl == g.avatarUrl) return;

    await (_db.update(_db.openChats)..where(
          (t) => t.id.equals(g.id) & t.isGroupChat.equals(true),
        ))
        .write(
          OpenChatsCompanion(
            username: Value(name),
            avatarUrl: Value(g.avatarUrl),
          ),
        );
  }

  // Gegenstueck zum Upsert: Gruppen, die lokal noch in der Chatliste stehen,
  // auf dem Server aber nicht mehr zu unseren gehoeren (Gruppe geloescht oder
  // wir wurden rausgeworfen), fliegen samt Verlauf raus. Server = Wahrheit.
  // Nur mit einer ERFOLGREICHEN Serverantwort aufrufen (siehe fetchMyGroups).
  Future<void> _pruneGroups(Set<int> serverGroupIds) async {
    final local = await (_db.select(
      _db.openChats,
    )..where((t) => t.isGroupChat.equals(true))).get();
    for (final chat in local) {
      if (!serverGroupIds.contains(chat.id)) {
        await _db.removeGroupLocally(chat.id);
      }
    }
  }

  // Holt fuer ALLE bekannten Chats das nach (DMs + jede Gruppe), ausgehend vom
  // jeweils gespeicherten SyncMarker. Wird beim (Re)connect aufgerufen.
  Future<void> _syncAll() async {
    final dmSyncMarker = await _db.getSyncMarker("dm");
    await _syncDmHistory(dmSyncMarker);

    // Discovery: ZUERST die Gruppen-Mitgliedschaften vom Server holen und je
    // Gruppe einen OpenChat sicherstellen. Ohne diesen Schritt waere die
    // Schleife unten nach einem frischen Login (clearDatabase beim Logout)
    // leer -> Gruppen wuerden nie nachgesynct. DMs entdecken ihre Partner
    // dagegen direkt aus dem globalen /messages/-Endpoint.
    final myGroups = await MessengerApiService.fetchMyGroups();
    if (myGroups != null) {
      for (final g in myGroups) {
        await _upsertGroupFromServer(g);
      }
      await _pruneGroups({for (final g in myGroups) g.id});
    }

    final groups = await (_db.select(
      _db.openChats,
    )..where((t) => t.isGroupChat.equals(true))).get();
    for (final i in groups) {
      final groupId = i.id;
      final groupSyncMarker = await _db.getSyncMarker("group:$groupId");
      await _syncGroupHistory(groupId, groupSyncMarker);
    }
  }

  static const _syncPageSize = 200;

  // Ueberlappung beim Nachsync: Der Server stempelt created_at beim START
  // der Transaktion, sichtbar wird die Nachricht erst beim Commit. Eine
  // langsame Transaktion kann also einen created_at VOR unserem Marker haben
  // und waere mit exklusivem `since` fuer immer uebersprungen. Darum fragen
  // wir ein paar Sekunden frueher an. Die doppelt geholten Nachrichten
  // fliegen beim Speichern raus (clientMsgId unique + insertOrIgnore), und
  // updateSyncMarker laesst den Marker nie zurueckspringen.
  static const _syncOverlap = Duration(seconds: 5);

  Future<void> _syncDmHistory(DateTime? since) async {
    final partners = <int>{};
    final wroteTo = <int>{};
    DateTime? newest;
    final from = since?.toUtc().subtract(_syncOverlap);
    var skip = 0;
    while (true) {
      final uri = Uri.parse('$_baseUrl/messages/').replace(
        queryParameters: {
          'limit': '$_syncPageSize',
          'skip': '$skip',
          if (from != null) 'since': from.toIso8601String(),
        },
      );
      final response = await ApiClient.get(uri);
      // Werfen statt still return: _doConnect fängt das ab, öffnet den WS
      // NICHT und plant einen Reconnect. Sonst springt der Marker über die Lücke.
      if (response.statusCode != 200) {
        throw Exception('DM-Sync: HTTP ${response.statusCode}');
      }
      final page = (jsonDecode(response.body) as List)
          .cast<Map<String, dynamic>>();

      // Phase 0: Was von dieser Seite habe ich schon? (EINE Abfrage)
      // Seit Live keinen Marker mehr schreibt, holt jeder Sync alles Live-
      // Empfangene nochmal - das soll nicht erneut entschluesselt werden.
      final known = await _db.knownStatuses(
        isGroup: false,
        clientMsgIds: [
          for (final m in page)
            if (m['client_msg_id'] case final String id) id,
        ],
      );
      final echoOnly = <String>[]; // bekannt + pending/failed -> nur auf sent

      // Phase 1: ganze Seite entschluesseln, OHNE DB-Transaktion.
      // _decryptDm holt evtl. einen Key uebers Netz - laege das in der
      // Transaktion, waere die DB so lange gesperrt und der Live-Empfang
      // muesste warten.
      final decrypted = <({
        int senderId,
        int recipientId,
        String plaintext,
        DateTime createdAt,
        String? clientMsgId,
      })>[];
      for (final m in page) {
        final senderId = m['sender_id'] as int;
        final recipientId = m['recipient_id'] as int;
        final createdAt = DateTime.parse(m['created_at'] as String).toUtc();
        // Partner = die Seite, die nicht ich bin
        final partnerId = senderId == _myUserId ? recipientId : senderId;
        final clientMsgId = m['client_msg_id'] as String?;

        // IMMER sammeln, auch fuer bekannte Nachrichten: sonst bliebe der
        // Marker stehen, wenn eine Seite nur aus Bekanntem besteht.
        partners.add(partnerId);
        if (senderId == _myUserId) wroteTo.add(partnerId);
        if (newest == null || createdAt.isAfter(newest)) newest = createdAt;

        // Schon da? Dann nicht entschluesseln. Ist sie noch pending/failed
        // (geht nur bei eigenen), nur das Sync-Echo merken.
        final status = known[clientMsgId];
        if (status != null) {
          if (status != MessageStatus.sent) echoOnly.add(clientMsgId!);
          continue;
        }

        // entschlüsseln
        final plaintext = await _decryptDm(m['message'] as String, partnerId);

        decrypted.add((
          senderId: senderId,
          recipientId: recipientId,
          plaintext: plaintext,
          createdAt: createdAt,
          clientMsgId: clientMsgId,
        ));
      } // Ende for

      // Phase 2: ganze Seite in EINER Transaktion speichern. Drift-Streams
      // feuern erst beim Commit -> 1 UI-Rebuild pro Seite statt bis zu 400.
      await _db.transaction(() async {
        for (final d in decrypted) {
          await _db.saveDm(
            senderId: d.senderId,
            recipientId: d.recipientId,
            message: d.plaintext,
            createdAt: d.createdAt,
            clientMsgId: d.clientMsgId,
          );

          // Sync-Echo: Server hat unsere Nachricht -> sent, auch wenn das Ack
          // verloren ging (insertOrIgnore hat die Zeile oben dann ignoriert).
          // Gilt auch fuer failed: was beim Server liegt, ist angekommen.
          if (d.senderId == _myUserId && d.clientMsgId != null) {
            await _db.markMessageStatus(
              isGroup: false,
              clientMsgId: d.clientMsgId!,
              status: MessageStatus.sent,
            );
          }
        }
        // Sync-Echo fuer die bekannten pending/failed aus Phase 0.
        for (final id in echoOnly) {
          await _db.markMessageStatus(
            isGroup: false,
            clientMsgId: id,
            status: MessageStatus.sent,
          );
        }
      });

      // Weniger als eine volle Seite = es gibt nichts Älteres mehr.
      if (page.length < _syncPageSize) break;
      skip += page.length;
    } // Ende while

    for (final partnerId in partners) {
      await _ensureDmOpenChat(
        partnerId,
        pending: !wroteTo.contains(partnerId),
      );
    }
    // Marker erst NACH der letzten Seite.
    if (newest != null) await _db.updateSyncMarker('dm', newest);
  }

  Future<void> _syncGroupHistory(int groupId, DateTime? since) async {
    DateTime? newestMessageTime;
    final from = since?.toUtc().subtract(_syncOverlap); // siehe _syncOverlap
    var skip = 0;
    while (true) {
      final uri = Uri.parse('$_baseUrl/messages/group/$groupId').replace(
        queryParameters: {
          'limit': '$_syncPageSize',
          'skip': '$skip',
          if (from != null) 'since': from.toIso8601String(),
        },
      );
      final response = await ApiClient.get(uri);
      // 403/404 = nicht mehr Mitglied bzw. Gruppe weg -> nur DIESE Gruppe
      // ueberspringen (aufraeumen macht _pruneGroups beim naechsten Sync).
      // Werfen wuerde den ganzen Messenger offline halten.
      if (response.statusCode == 403 || response.statusCode == 404) return;
      // Alles andere wie bei DMs: werfen -> _doConnect plant Reconnect.
      if (response.statusCode != 200) {
        throw Exception('Gruppen-Sync $groupId: HTTP ${response.statusCode}');
      }
      final page = (jsonDecode(response.body) as List)
          .cast<Map<String, dynamic>>();

      // Phase 0: Was von dieser Seite habe ich schon? Siehe _syncDmHistory.
      final known = await _db.knownStatuses(
        isGroup: true,
        clientMsgIds: [
          for (final m in page)
            if (m['client_msg_id'] case final String id) id,
        ],
      );
      final echoOnly = <String>[]; // bekannt + pending/failed -> nur auf sent

      // Phase 1: entschluesseln ohne Transaktion (Sender-Key kann uebers
      // Netz kommen), siehe _syncDmHistory.
      final decrypted = <({
        int senderId,
        int groupChatId,
        String plaintext,
        DateTime createdAt,
        String? clientMsgId,
      })>[];
      for (final m in page) {
        final createdAt = DateTime.parse(m['created_at'] as String).toUtc();
        final clientMsgId = m['client_msg_id'] as String?;

        // IMMER merken, auch fuer bekannte (sonst bleibt der Marker stehen).
        if (newestMessageTime == null ||
            createdAt.isAfter(newestMessageTime)) {
          newestMessageTime = createdAt;
        }

        // Schon da? Nicht entschluesseln, hoechstens Sync-Echo merken.
        final status = known[clientMsgId];
        if (status != null) {
          if (status != MessageStatus.sent) echoOnly.add(clientMsgId!);
          continue;
        }

        final plaintext = await _decryptGroup(
          m['message'] as String,
          groupId,
          m['key_version'] as int?,
        );

        decrypted.add((
          senderId: m['sender_id'] as int,
          groupChatId: m['group_chat_id'] as int,
          plaintext: plaintext,
          createdAt: createdAt,
          clientMsgId: clientMsgId,
        ));
      } // Ende for

      // Phase 2: ganze Seite in EINER Transaktion (1 Stream-Feuer pro Seite).
      await _db.transaction(() async {
        for (final d in decrypted) {
          await _db.saveGroupMessage(
            senderId: d.senderId,
            groupChatId: d.groupChatId,
            message: d.plaintext,
            createdAt: d.createdAt,
            clientMsgId: d.clientMsgId,
          );

          // Sync-Echo wie bei DMs: eigene Nachricht vom Server -> sent.
          if (d.senderId == _myUserId && d.clientMsgId != null) {
            await _db.markMessageStatus(
              isGroup: true,
              clientMsgId: d.clientMsgId!,
              status: MessageStatus.sent,
            );
          }
        }
        // Sync-Echo fuer die bekannten pending/failed aus Phase 0.
        for (final id in echoOnly) {
          await _db.markMessageStatus(
            isGroup: true,
            clientMsgId: id,
            status: MessageStatus.sent,
          );
        }
      });

      // Weniger als eine volle Seite = es gibt nichts Aelteres mehr.
      if (page.length < _syncPageSize) break;
      skip += page.length;
    } // Ende while

    // Nichts Neues -> kein Chat anlegen, Marker bleibt.
    if (newestMessageTime == null) return;
    await _ensureGroupOpenChat(groupId);
    // Marker erst NACH der letzten Seite (wie bei DMs).
    await _db.updateSyncMarker('group:$groupId', newestMessageTime);
  }
}