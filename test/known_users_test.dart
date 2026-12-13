// Absendernamen in Gruppen (Schema v14): prueft die zwei Stellen, die der
// Analyzer nicht sieht — dass Value(null) wirklich ueberschreibt und dass
// recentGroupSenderIds nach "zuletzt geschrieben" sortiert.

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ranked/local_data/database.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase.forTesting(NativeDatabase.memory()));
  tearDown(() => db.close());

  test('Upsert mit null loescht Bild und Namen wirklich', () async {
    await db.upsertKnownUsers([
      (userId: 5, username: 'anna', avatarUrl: 'https://x/a.jpg'),
    ]);
    // Bild geloescht, Name bleibt.
    await db.upsertKnownUsers([(userId: 5, username: 'anna', avatarUrl: null)]);
    var users = await db.watchKnownUsers().first;
    expect(users[5]!.username, 'anna');
    expect(users[5]!.avatarUrl, isNull);

    // Konto geloescht -> Zeile bleibt, Name null.
    await db.upsertKnownUsers([(userId: 5, username: null, avatarUrl: null)]);
    users = await db.watchKnownUsers().first;
    expect(users.containsKey(5), isTrue);
    expect(users[5]!.username, isNull);
  });

  test('recentGroupSenderIds: ohne mich, zuletzt Schreibender zuerst',
      () async {
    const me = 1;
    final t0 = DateTime.utc(2026, 12, 13, 10);
    Future<void> msg(int sender, int group, int minute) => db.saveGroupMessage(
          senderId: sender,
          groupChatId: group,
          message: 'x',
          createdAt: t0.add(Duration(minutes: minute)),
        );

    await msg(7, 10, 0);
    await msg(8, 10, 1);
    await msg(me, 10, 2);
    await msg(7, 10, 3); // 7 schreibt nochmal -> jetzt neuester
    await msg(9, 99, 4); // andere Gruppe

    expect(
      await db.recentGroupSenderIds(groupChatId: 10, myUserId: me),
      [7, 8],
    );
    expect(
      await db.recentGroupSenderIds(groupChatId: 10, myUserId: me, limit: 1),
      [7],
    );
  });
}
