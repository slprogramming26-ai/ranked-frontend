import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'tables.dart';

part 'database.g.dart';

@DriftDatabase(
  tables: [
    UserSearchHistory,
    DmChatHistory,
    GroupChatHistory,
    OpenChats,
    SyncMarkers,
    PostDrafts,
    KnownUsers,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(driftDatabase(name: 'ranked'));

  // Fuer Tests: beliebiger Executor, z.B. NativeDatabase.memory() -> frische
  // DB im RAM pro Test, nichts landet auf der Platte.
  AppDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 14;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      if (from < 6) {
        // Wechsel auf Text-Storage macht die alten Integer-Zeitwerte unlesbar.
        // Alle Tabellen mit DateTime-Spalten sind reiner Cache -> verwerfen und
        // neu bauen; der Sync vom Server fuellt sie wieder.
        await m.deleteTable('user_search_history');
        await m.deleteTable('dm_chat_history');
        await m.deleteTable('group_chat_history');
        await m.createTable(userSearchHistory);
        await m.createTable(dmChatHistory);
        await m.createTable(groupChatHistory);

        // OpenChats behalten (Gruppen-Mitgliedschaften kann der Client nicht neu
        // vom Server holen), nur die alte lastSyncedAt-Spalte entfernen.
        await m.alterTable(TableMigration(openChats));

        // Neue zentrale Marker-Tabelle.
        await m.createTable(syncMarkers);
      }
      if (from < 7) {
        // client_msg_id (Idempotenz-Key) kommt an die Message-Tabellen.
        // SQLite kann eine UNIQUE-Spalte nicht per ALTER nachruesten -> wir
        // bauen die reinen Cache-Tabellen neu. Die Marker werfen wir mit weg,
        // damit der naechste connect() einen VOLLEN Re-Sync macht und die neue
        // Spalte fuellt (sonst blieben die alten Zeilen ohne Key liegen).
        await m.deleteTable('dm_chat_history');
        await m.deleteTable('group_chat_history');
        await m.deleteTable('sync_markers');
        await m.createTable(dmChatHistory);
        await m.createTable(groupChatHistory);
        await m.createTable(syncMarkers);
      }
      if (from < 8) {
        // createTable baut die Tabelle nach aktuellem Schema -> draft_type ist
        // hier schon drin, Schritt 9 wird nicht mehr gebraucht.
        await m.createTable(postDrafts);
      } else if (from < 9) {
        await m.addColumn(postDrafts, postDrafts.draftType);
      }
      if (from < 10) {
        // Chat-Anfragen: Spalte mit Default false anhaengen — Bestandschats
        // gelten damit als angenommen, kein Tabellen-Neubau noetig.
        await m.addColumn(openChats, openChats.isPending);
      }
      if (from < 11) {
        // "Public Post"-Toggle war funktionslos (Frontend + Backend) -> raus.
        await m.alterTable(TableMigration(postDrafts));
      }
      if (from < 12) {
        // Unique-Index auf OpenChats(id, isGroupChat), siehe tables.dart.
        // Erst Duplikate wegraeumen, sonst scheitert CREATE UNIQUE INDEX.
        // Regel: Loesche eine Zeile, wenn es einen "besseren Zwilling" gibt.
        // Besser = angenommen (is_pending 0) vor Anfrage (1), bei Gleichstand
        // die aeltere Zeile (kleinere local_id). Der Verlauf haengt nicht an
        // local_id -> es geht keine Nachricht verloren.
        await customStatement('''
          DELETE FROM open_chats
          WHERE EXISTS (
            SELECT 1 FROM open_chats o2
            WHERE o2.id = open_chats.id
              AND o2.is_group_chat = open_chats.is_group_chat
              AND (o2.is_pending < open_chats.is_pending
                   OR (o2.is_pending = open_chats.is_pending
                       AND o2.local_id < open_chats.local_id))
          )
        ''');
        await m.createIndex(openChatsPeer);
      }
      if (from < 13) {
        // Outbox: status-Spalte an beide Verlaufs-Tabellen. Nicht unique +
        // fester Default -> einfaches ALTER TABLE ADD COLUMN reicht, kein
        // Neubau. Alle Bestandszeilen bekommen 'sent' (kamen vom Server oder
        // wurden schon gesendet).
        await m.addColumn(dmChatHistory, dmChatHistory.status);
        await m.addColumn(groupChatHistory, groupChatHistory.status);
      }
      if (from < 14) {
        await m.createTable(knownUsers);
      }
    },
  );

  // ------------------------------------------------------------------
  //  User-Such-Historie
  // ------------------------------------------------------------------

  Future<void> saveUserSearchHistory(
    int userId,
    String username, {
    String? avatarUrl,
    String? vibe1,
    String? vibe2,
  }) async {
    await into(userSearchHistory).insert(
      UserSearchHistoryCompanion(
        userId: Value(userId),
        username: Value(username),
        avatarUrl: Value(avatarUrl),
        vibe1: Value(vibe1),
        vibe2: Value(vibe2),
      ),
    );
  }

  Future<List<UserSearchHistoryData>> getRecentSearches({int limit = 20}) {
    return (select(userSearchHistory)
          ..orderBy([(t) => OrderingTerm.desc(t.clickedAt)])
          ..limit(limit))
        .get();
  }

  Stream<List<UserSearchHistoryData>> watchRecentSearches({int limit = 20}) {
    return (select(userSearchHistory)
          ..orderBy([(t) => OrderingTerm.desc(t.clickedAt)])
          ..limit(limit))
        .watch();
  }

  Future<int> clearSearchHistory() => delete(userSearchHistory).go();

  Future<void> saveDm({
    required int senderId,
    required int recipientId,
    required String message,
    required DateTime createdAt,
    String? clientMsgId,
    MessageStatus? status,
  }) async {
    // insertOrIgnore: kollidiert clientMsgId mit einer schon vorhandenen Zeile
    // (Echo <-> spaeter gesyncte Server-Zeile), wird der zweite Insert verworfen
    // statt zu duplizieren. clientMsgId == null -> kein Konflikt (mehrere NULLs
    // erlaubt), verhaelt sich wie ein normaler Insert.
    await into(dmChatHistory).insert(
      DmChatHistoryCompanion(
        senderId: Value(senderId),
        recipientId: Value(recipientId),
        message: Value(message),
        createdAt: Value(createdAt),
        clientMsgId: Value(clientMsgId),
        status: Value.absentIfNull(status),
      ),
      mode: InsertMode.insertOrIgnore,
    );
  }

  Future<void> saveGroupMessage({
    required int senderId,
    required int groupChatId,
    required String message,
    required DateTime createdAt,
    String? clientMsgId,
    MessageStatus? status,
  }) async {
    await into(groupChatHistory).insert(
      GroupChatHistoryCompanion(
        senderId: Value(senderId),
        groupChatId: Value(groupChatId),
        message: Value(message),
        createdAt: Value(createdAt),
        clientMsgId: Value(clientMsgId),
        status: Value.absentIfNull(status),
      ),
      mode: InsertMode.insertOrIgnore,
    );
  }

  Future<void> markMessageStatus({
    required bool isGroup,
    required String clientMsgId,
    required MessageStatus status,
  }) async {
    if (isGroup) {
      await (update(groupChatHistory)
            ..where((t) => t.clientMsgId.equals(clientMsgId)))
          .write(GroupChatHistoryCompanion(status: Value(status)));
    } else {
      await (update(dmChatHistory)
            ..where((t) => t.clientMsgId.equals(clientMsgId)))
          .write(DmChatHistoryCompanion(status: Value(status)));
    }
  }

  // Sync: Welche dieser clientMsgIds habe ich schon, und mit welchem Status?
  // EINE Abfrage pro Seite statt einer pro Nachricht. Nicht enthalten = neu.
  // Nur eigene Zeilen koennen pending/failed sein, fremde stehen immer auf
  // sent (Default) -> der Status allein sagt dem Sync, was zu tun ist.
  Future<Map<String, MessageStatus>> knownStatuses({
    required bool isGroup,
    required List<String> clientMsgIds,
  }) async {
    if (clientMsgIds.isEmpty) return {};
    if (isGroup) {
      final rows = await (select(groupChatHistory)
            ..where((t) => t.clientMsgId.isIn(clientMsgIds)))
          .get();
      return {for (final r in rows) r.clientMsgId!: r.status};
    } else {
      final rows = await (select(dmChatHistory)
            ..where((t) => t.clientMsgId.isIn(clientMsgIds)))
          .get();
      return {for (final r in rows) r.clientMsgId!: r.status};
    }
  }

  // Outbox: eigene, noch unbestaetigte Nachrichten — aelteste zuerst, damit
  // der Retry die Reihenfolge im Chat einhaelt. Ohne clientMsgId kein Retry
  // (der Server koennte das Duplikat nicht erkennen).
  Future<List<DmChatHistoryData>> getPendingDms(int myUserId) {
    return (select(dmChatHistory)
          ..where(
            (t) =>
                t.senderId.equals(myUserId) &
                t.status.equalsValue(MessageStatus.pending) &
                t.clientMsgId.isNotNull(),
          )
          ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
        .get();
  }

  Future<List<GroupChatHistoryData>> getPendingGroupMessages(int myUserId) {
    return (select(groupChatHistory)
          ..where(
            (t) =>
                t.senderId.equals(myUserId) &
                t.status.equalsValue(MessageStatus.pending) &
                t.clientMsgId.isNotNull(),
          )
          ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
        .get();
  }

  // Logout-Warnung: alles, was der DB-Wipe beim Abmelden unwiderruflich
  // loescht, obwohl der Partner es nie bekommen hat. failed zaehlt mit —
  // die kann man vorher noch per "Erneut senden" retten. Kein senderId-Filter
  // noetig: pending/failed setzt nur der eigene Sendepfad, eingehende
  // Nachrichten stehen immer auf dem Default sent.
  Future<int> countUnsentMessages() async {
    const unsent = [MessageStatus.pending, MessageStatus.failed];

    // countAll(filter:) = SELECT COUNT(*) ... WHERE status IN (...).
    // Den Ausdruck in einer Variable halten: read() braucht dieselbe Instanz.
    final dmCount = countAll(filter: dmChatHistory.status.isInValues(unsent));
    final groupCount =
        countAll(filter: groupChatHistory.status.isInValues(unsent));

    final dms = await (selectOnly(dmChatHistory)..addColumns([dmCount]))
        .map((row) => row.read(dmCount) ?? 0)
        .getSingle();
    final groups = await (selectOnly(groupChatHistory)
          ..addColumns([groupCount]))
        .map((row) => row.read(groupCount) ?? 0)
        .getSingle();
    return dms + groups;
  }

  // Chat-Fenster: Wir laden nie den kompletten Verlauf in den Speicher,
  // sondern nur die juengsten N Nachrichten. Dafuer MUSS absteigend sortiert
  // werden (neueste zuerst) — nur so greift das LIMIT das richtige Ende.
  static const chatWindowSize = 200;

  Stream<List<DmChatHistoryData>> watchDmConversation({
    required int myUserId,
    required int otherUserId,
  }) {
    return (select(dmChatHistory)
          ..where(
            (t) =>
                (t.senderId.equals(myUserId) &
                    t.recipientId.equals(otherUserId)) |
                (t.senderId.equals(otherUserId) &
                    t.recipientId.equals(myUserId)),
          )
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)])
          ..limit(chatWindowSize))
        .watch();
  }

  Stream<List<GroupChatHistoryData>> watchGroupConversation({
    required int groupChatId,
  }) {
    return (select(groupChatHistory)
          ..where((t) => t.groupChatId.equals(groupChatId))
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)])
          ..limit(chatWindowSize))
        .watch();
  }

  // Fuer den Retry: die eigene Nachricht anhand ihrer client_msg_id.
  Future<DmChatHistoryData?> getOwnDm(String clientMsgId) {
    return (select(dmChatHistory)
          ..where((t) => t.clientMsgId.equals(clientMsgId)))
        .getSingleOrNull();
  }

  Future<GroupChatHistoryData?> getOwnGroupMessage(String clientMsgId) {
    return (select(groupChatHistory)
          ..where((t) => t.clientMsgId.equals(clientMsgId)))
        .getSingleOrNull();
  }

  // Loescht NUR failed-Nachrichten: eine schon gesendete kann so nie lokal
  // verschwinden, auch nicht durch einen UI-Bug. Rueckgabe = geloeschte Zeilen.
  Future<int> deleteFailedMessage({
    required bool isGroup,
    required String clientMsgId,
  }) {
    if (isGroup) {
      return (delete(groupChatHistory)
            ..where(
              (t) =>
                  t.clientMsgId.equals(clientMsgId) &
                  t.status.equalsValue(MessageStatus.failed),
            ))
          .go();
    }
    return (delete(dmChatHistory)
          ..where(
            (t) =>
                t.clientMsgId.equals(clientMsgId) &
                t.status.equalsValue(MessageStatus.failed),
          ))
        .go();
  }


  Stream<List<OpenChat>> watchAllContacts() {
    return select(openChats).watch();
  }

  Stream<OpenChat?> watchOpenChat({
    required int id,
    required bool isGroupChat,
  }) {
    return (select(openChats)
          ..where((t) => t.id.equals(id) & t.isGroupChat.equals(isGroupChat))
          ..limit(1))
        .watch()
        .map((rows) => rows.isEmpty ? null : rows.first);
  }

  // Liest den Marker fuer einen Scope ("dm" / "group:<id>").
  // null = noch nie gesynct -> Aufrufer holt kompletten Verlauf.
  Future<DateTime?> getSyncMarker(String key) async {
    final row = await (select(
      syncMarkers,
    )..where((t) => t.key.equals(key))).getSingleOrNull();
    return row?.lastSyncedAt;
  }

  // Setzt den Marker auf max(bestehend, ts). Aelteres ueberschreibt nie.
  Future<void> updateSyncMarker(String key, DateTime ts) async {
    final existing = await getSyncMarker(key);
    if (existing != null && !ts.isAfter(existing)) return;
    await into(syncMarkers).insertOnConflictUpdate(
      SyncMarkersCompanion(key: Value(key), lastSyncedAt: Value(ts)),
    );
  }

  Future<List<OpenChat>> getAllContacts() => select(openChats).get();

  // Raeumt eine Gruppe lokal komplett weg: Chatlisten-Eintrag, Verlauf und
  // Sync-Marker. Fuer Gruppen, die es fuer uns nicht mehr gibt (geloescht
  // oder rausgeworfen) — beim normalen Verlassen bleibt der Verlauf liegen.
  // Transaktion: entweder alles weg oder nichts, keine halben Leichen.
  Future<void> removeGroupLocally(int groupChatId) {
    return transaction(() async {
      await (delete(openChats)..where(
            (t) => t.id.equals(groupChatId) & t.isGroupChat.equals(true),
          ))
          .go();
      await (delete(
        groupChatHistory,
      )..where((t) => t.groupChatId.equals(groupChatId))).go();
      await (delete(
        syncMarkers,
      )..where((t) => t.key.equals('group:$groupChatId'))).go();
    });
  }

  // ------------------------------------------------------------------
  //  Bekannte User (Absendernamen in Gruppen)
  // ------------------------------------------------------------------

  // Schreibt die participants-Antwort. Ein Eintrag mit username == null
  // markiert ein geloeschtes Konto -> deshalb kein eigenes delete noetig.
  // WICHTIG: Value(x) statt Value.absentIfNull(x). Value(null) schreibt
  // wirklich NULL (geloeschtes Bild / Konto), absentIfNull liesse den alten
  // Wert stehen -> toter Bild-Link bzw. Name eines geloeschten Kontos.
  Future<void> upsertKnownUsers(
    List<({int userId, String? username, String? avatarUrl})> users,
  ) async {
    if (users.isEmpty) return;
    await batch((b) {
      b.insertAllOnConflictUpdate(knownUsers, [
        for (final u in users)
          KnownUsersCompanion(
            userId: Value(u.userId),
            username: Value(u.username),
            avatarUrl: Value(u.avatarUrl),
          ),
      ]);
    });
  }

  // Ganze Tabelle als Map userId -> User. Bewusst kein Filter nach IDs:
  // im Chat kommen laufend neue Absender dazu, ein ID-Filter muesste jedes
  // Mal neu abonniert werden. Die Tabelle bleibt klein.
  Stream<Map<int, KnownUser>> watchKnownUsers() {
    return select(knownUsers)
        .watch()
        .map((rows) => {for (final r in rows) r.userId: r});
  }

  // check_ids fuer participants: alle fremden Absender, die lokal in dieser
  // Gruppe geschrieben haben — wer zuletzt schrieb, zuerst. Der Server nimmt
  // hoechstens 200 IDs (sonst 422) -> bei mehr fallen die am laengsten
  // stillen weg, die sind fuer die Anzeige am unwichtigsten.
  Future<List<int>> recentGroupSenderIds({
    required int groupChatId,
    required int myUserId,
    int limit = 200,
  }) {
    final lastWrote = groupChatHistory.createdAt.max();
    final query = selectOnly(groupChatHistory)
      ..addColumns([groupChatHistory.senderId])
      ..where(
        groupChatHistory.groupChatId.equals(groupChatId) &
            groupChatHistory.senderId.equals(myUserId).not(),
      )
      ..groupBy([groupChatHistory.senderId])
      ..orderBy([OrderingTerm.desc(lastWrote)])
      ..limit(limit);
    return query.map((row) => row.read(groupChatHistory.senderId)!).get();
  }

  // ------------------------------------------------------------------
  //  Post-Entwurf (genau eine Zeile, id = 0)
  // ------------------------------------------------------------------

  // insertOnConflictUpdate + feste id 0: existiert schon ein Entwurf, wird
  // er ueberschrieben statt eine zweite Zeile anzulegen.
  Future<void> savePostDraft({
    required String title,
    required String content,
    String? tag,
    String? imagePath,
    String draftType = 'post',
  }) async {
    await into(postDrafts).insertOnConflictUpdate(
      PostDraftsCompanion(
        id: const Value(0),
        draftType: Value(draftType),
        title: Value(title),
        content: Value(content),
        tag: Value(tag),
        imagePath: Value(imagePath),
        savedAt: Value(DateTime.now()),
      ),
    );
  }

  // PATCH: haengt nur das Bild an den bestehenden Entwurf, Titel/Text/Tag
  // bleiben unberuehrt (alle anderen Companion-Felder sind Value.absent()).
  // Gibt es noch keinen Entwurf (Kamera ohne getippten Text geoeffnet),
  // wird stattdessen ein leerer mit dem Bild angelegt.
  Future<void> attachImageToPostDraft(String imagePath) async {
    final updated = await (update(postDrafts)..where((t) => t.id.equals(0)))
        .write(
          PostDraftsCompanion(
            imagePath: Value(imagePath),
            savedAt: Value(DateTime.now()),
          ),
        );
    if (updated == 0) {
      await savePostDraft(title: '', content: '', imagePath: imagePath);
    }
  }

  // null = kein Entwurf vorhanden.
  Future<PostDraft?> getPostDraft() =>
      (select(postDrafts)..where((t) => t.id.equals(0))).getSingleOrNull();

  Future<void> deletePostDraft() async {
    await delete(postDrafts).go();
  }

  Future<void> clearDatabase() async {
    await transaction(() async {
      for (final table in allTables.toList().reversed) {
        await delete(table).go();
      }
    });
  }
}
