
import 'package:drift/drift.dart';

class UserSearchHistory extends Table {

  IntColumn get id => integer().autoIncrement()();

  IntColumn get userId => integer()();
  TextColumn get username => text()();
  TextColumn get avatarUrl => text().nullable()();
  TextColumn get vibe1 => text().nullable()();
  TextColumn get vibe2 => text().nullable()();
  DateTimeColumn get clickedAt => dateTime().withDefault(currentDateAndTime)();
}


// Outbox-Status einer Nachricht (Schema v13).
// pending = lokal gespeichert, Server hat noch nicht bestaetigt (kein ack).
// sent    = Server hat sie gespeichert (ack) ODER sie kam vom Server
//           (fremde Nachricht, Sync) -> Default fuer alles, was nicht wir senden.
// failed  = Server hat endgueltig abgelehnt (error mit retryable=false).
// Als textEnum gespeichert: in der DB steht lesbar 'pending'/'sent'/'failed',
// Umsortieren des Enums macht keine Daten kaputt (anders als intEnum).
enum MessageStatus { pending, sent, failed }

class DmChatHistory extends Table {

  IntColumn get id => integer().autoIncrement()();
  IntColumn get senderId => integer()();
  IntColumn get recipientId => integer()();
  TextColumn get message => text()();
  DateTimeColumn get createdAt => dateTime()();

  // Idempotenz-Key: vom Client beim Senden erzeugte UUID. Wandert mit zum Server,
  // kommt in WS-Push UND REST-Sync zurueck. unique -> das lokale Echo und die
  // spaeter gesyncte Server-Zeile haben denselben Key, der zweite Insert wird
  // ignoriert (insertOrIgnore) statt zu duplizieren. nullable, weil alte/fremde
  // Nachrichten (noch) keinen Key haben; mehrere NULLs sind in SQLite erlaubt.
  TextColumn get clientMsgId => text().nullable().unique()();

  // Siehe MessageStatus. Default sent -> Bestandszeilen und alle eingehenden
  // Nachrichten brauchen keinen eigenen Wert.
  TextColumn get status => textEnum<MessageStatus>()
      .withDefault(Constant(MessageStatus.sent.name))();

}

class GroupChatHistory extends Table {

  IntColumn get id => integer().autoIncrement()();
  IntColumn get senderId => integer()();
  IntColumn get groupChatId => integer()();
  TextColumn get message => text()();
  DateTimeColumn get createdAt => dateTime()();

  // Siehe DmChatHistory.clientMsgId.
  TextColumn get clientMsgId => text().nullable().unique()();

  // Siehe DmChatHistory.status.
  TextColumn get status => textEnum<MessageStatus>()
      .withDefault(Constant(MessageStatus.sent.name))();

}

// Ein Chat-Partner bzw. eine Gruppe darf nur EINMAL in der Chatliste stehen.
// Schützt vor Races (zwei Live-Events, Sync gegen Live), die sonst doppelte
// Zeilen erzeugen -> getSingleOrNull wirft -> Messenger bleibt offline.
@TableIndex(
  name: 'open_chats_peer',
  columns: {#id, #isGroupChat},
  unique: true,
)

class OpenChats extends Table {

  IntColumn get localId => integer().autoIncrement()(); //id dieses chats (nur auf handy)
  BoolColumn get isGroupChat => boolean()();
  IntColumn get id => integer()(); //id des gruppenchats, nutzer auf server
  TextColumn get username => text().withDefault(const Constant('New'))();
  TextColumn get avatarUrl => text().nullable()();

  // Chat-Anfrage: true = ein Fremder hat diesen Chat per Erstnachricht
  // eroeffnet und der User hat ihn noch nicht angenommen. Default false ->
  // Bestandschats nach der Migration und alle selbst gestarteten Chats
  // (User-Suche, Gruppen-Beitritt) gelten als angenommen.
  BoolColumn get isPending => boolean().withDefault(const Constant(false))();

}

// Namen + Bilder von Gruppen-Absendern (Schema v14), gefuellt ueber
// GET /group_chat/{id}/participants. Global ueber alle Gruppen.
// Keine Zeile        -> User (noch) unbekannt, UI zeigt "Unbekannt".
// username == null   -> Konto geloescht (Server: state "deleted").
class KnownUsers extends Table {
  IntColumn get userId => integer()();
  TextColumn get username => text().nullable()();
  TextColumn get avatarUrl => text().nullable()();

  @override
  Set<Column> get primaryKey => {userId};
}

// Entwurf des Create-Post-Screens. Wird VOR dem Kamera-Start geschrieben,
// damit Titel/Text/Tag den Prozesstod ueberleben (Samsung killt die App bei
// RAM-Druck, waehrend die Kamera offen ist). Es gibt hoechstens EINEN Entwurf:
// id ist immer 0, ein neuer Save ueberschreibt den alten.
class PostDrafts extends Table {

  IntColumn get id => integer()();
  // Wer hat die Kamera angefordert? retrieveLostData() ist global, das
  // gerettete Foto muss aber in den richtigen Flow zurueck:
  // 'post' -> create_post (Titel/Text/Tag werden mitgerettet),
  // 'story' -> story_create_screen (reiner Marker, sonst alles leer).
  TextColumn get draftType => text().withDefault(const Constant('post'))();
  TextColumn get title => text()();
  TextColumn get content => text()();
  TextColumn get tag => text().nullable()();
  TextColumn get imagePath => text().nullable()();
  DateTimeColumn get savedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};

}

// Zentraler Sync-Marker-Speicher (Key-Value).
// key = "dm" fuer alle Direktnachrichten (ein globaler Endpoint -> ein Marker),
//       "group:<id>" pro Gruppe (ein Endpoint pro Gruppe -> ein Marker je Gruppe).
// lastSyncedAt = neuester created_at, den wir fuer diesen Scope gesehen haben.
class SyncMarkers extends Table {

  TextColumn get key => text()();
  DateTimeColumn get lastSyncedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {key};

}