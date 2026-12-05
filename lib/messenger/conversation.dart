import '../local_data/database.dart';
import '../local_data/tables.dart' show MessageStatus;
import 'messenger_api_service.dart';

typedef ChatHeader = ({String title, String? avatarUrl});

class ChatMessage {
  final int senderId;
  final String message;
  final DateTime createdAt;
  final MessageStatus status;
  // null bei alten Nachrichten (vor der Outbox) und bei eingehenden von
  // aelteren App-Versionen. Eigene failed-Nachrichten haben immer eine.
  final String? clientMsgId;

  const ChatMessage({
    required this.senderId,
    required this.message,
    required this.createdAt,
    required this.status,
    this.clientMsgId,
  });
}

abstract class Conversation {
  String get title;
  String? get avatarUrl;
  int get myUserId;
  Stream<List<ChatMessage>> watch();
  Stream<ChatHeader> watchHeader();
  void send(String text);

  /// Eigene failed-Nachricht erneut senden (gleiche client_msg_id).
  Future<void> retry(ChatMessage msg);

  /// Eigene failed-Nachricht lokal loeschen. Schon gesendete bleiben
  /// (Schutz in AppDatabase.deleteFailedMessage).
  Future<void> deleteFailed(ChatMessage msg);
}

class DmConversation implements Conversation {
  final int peerId;
  @override
  final int myUserId;
  final AppDatabase db;
  final MessengerApiService service;

  // Anzeige-Daten aus der OpenChats-Zeile (Chatliste). Nullable, weil ein
  // Chat theoretisch auch ohne bekannten Namen geoeffnet werden kann —
  // dann greift der Fallback in `title`.
  final String? displayName;
  @override
  final String? avatarUrl;

  DmConversation({
    required this.peerId,
    required this.myUserId,
    required this.db,
    required this.service,
    this.displayName,
    this.avatarUrl,
  });

  @override
  String get title => displayName ?? 'User $peerId';

  @override
  void send(String text) {
    if (text.trim().isEmpty) return;
    service.sendDirectMessage(peerId, text);
  }

  // Ohne clientMsgId kein Retry/Loeschen: der Server koennte das Duplikat
  // nicht erkennen. Betrifft nur Alt-Nachrichten, die nie failed sind.
  @override
  Future<void> retry(ChatMessage msg) async {
    final id = msg.clientMsgId;
    if (id == null) return;
    await service.retryMessage(isGroup: false, clientMsgId: id);
  }

  @override
  Future<void> deleteFailed(ChatMessage msg) async {
    final id = msg.clientMsgId;
    if (id == null) return;
    await db.deleteFailedMessage(isGroup: false, clientMsgId: id);
  }

  @override
  Stream<List<ChatMessage>> watch() {
    // Die DB liefert absteigend (neueste zuerst, wegen des LIMIT-Fensters).
    // Die UI-Logik (Datums-Trenner, Gruppierung) denkt chronologisch —
    // deshalb hier einmal umdrehen.
    return db
        .watchDmConversation(myUserId: myUserId, otherUserId: peerId)
        .map(
          (rows) => rows.reversed
              .map(
                (r) => ChatMessage(
                  senderId: r.senderId,
                  message: r.message,
                  createdAt: r.createdAt,
                  clientMsgId: r.clientMsgId,
                  status: r.status,
                ),
              )
              .toList(),
        );
  }

  @override
  Stream<ChatHeader> watchHeader() => db
      .watchOpenChat(id: peerId, isGroupChat: false)
      .map(
        (row) => (
          title: row?.username ?? title, // Zeile weg -> Schnappschuss
          avatarUrl: row == null ? avatarUrl : row.avatarUrl,
        ),
      )
      .distinct();
}

class GroupConversation implements Conversation {
  final int groupChatId;
  @override
  final int myUserId;
  final AppDatabase db;
  final MessengerApiService service;

  final String? displayName;
  @override
  final String? avatarUrl;

  GroupConversation({
    required this.groupChatId,
    required this.myUserId,
    required this.db,
    required this.service,
    this.displayName,
    this.avatarUrl,
  });

  @override
  Stream<List<ChatMessage>> watch() {
    // Wie im DM: DB liefert absteigend (LIMIT-Fenster), UI will chronologisch.
    return db
        .watchGroupConversation(groupChatId: groupChatId)
        .map(
          (rows) => rows.reversed
              .map(
                (r) => ChatMessage(
                  senderId: r.senderId,
                  message: r.message,
                  createdAt: r.createdAt,
                  clientMsgId: r.clientMsgId,
                  status: r.status,
                ),
              )
              .toList(),
        );
  }

  @override
  Stream<ChatHeader> watchHeader() => db
      .watchOpenChat(id: groupChatId, isGroupChat: true)
      .map(
        (row) => (
          title: row?.username ?? title, // Zeile weg -> Schnappschuss
          avatarUrl: row == null ? avatarUrl : row.avatarUrl,
        ),
      )
      .distinct();

  @override
  void send(String text) {
    if (text.trim().isEmpty) return;
    service.sendGroupMessage(groupChatId, text);
  }

  // Siehe DmConversation.retry/deleteFailed.
  @override
  Future<void> retry(ChatMessage msg) async {
    final id = msg.clientMsgId;
    if (id == null) return;
    await service.retryMessage(isGroup: true, clientMsgId: id);
  }

  @override
  Future<void> deleteFailed(ChatMessage msg) async {
    final id = msg.clientMsgId;
    if (id == null) return;
    await db.deleteFailedMessage(isGroup: true, clientMsgId: id);
  }

  @override
  String get title => displayName ?? 'Gruppe $groupChatId';
}
