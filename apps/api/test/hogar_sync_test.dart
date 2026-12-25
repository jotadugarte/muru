import 'package:muru_api/src/sync_store.dart';
import 'package:muru_sync_contracts/muru_sync_contracts.dart';
import 'package:postgres/postgres.dart';
import 'package:test/test.dart';

/// REQ-SYNC-005 — LWW for Hogar structured entities
void main() {
  late SyncStore store;

  setUp(() async {
    store = await SyncStore.connect(
      endpoint: 'localhost',
      port: 5432,
      database: 'muru_test',
      username: 'muru',
      password: 'muru',
      sslMode: SslMode.disable,
    );
    await store.resetForTests();
  });

  tearDown(() async {
    await store.close();
  });

  test('[REQ-SYNC-005] LWW for expense shares payload', () async {
    await store.push(rows: [
      SyncRow(
        entityType: SyncEntityTypes.expense,
        entityId: 'e1',
        payload: {
          'principalAmount': 40,
          'currency': 'CRC',
          'shares': [
            {'participantId': 'p1', 'amount': 40},
          ],
        },
        writtenAt: DateTime.utc(2026, 1, 1),
        revision: 1,
      ),
    ]);
    await store.push(rows: [
      SyncRow(
        entityType: SyncEntityTypes.expense,
        entityId: 'e1',
        payload: {
          'principalAmount': 100,
          'currency': 'CRC',
          'shares': [
            {'participantId': 'p1', 'amount': 60},
            {'participantId': 'p2', 'amount': 40},
          ],
        },
        writtenAt: DateTime.utc(2026, 1, 3),
        revision: 2,
      ),
    ]);
    await store.push(rows: [
      SyncRow(
        entityType: SyncEntityTypes.expense,
        entityId: 'e1',
        payload: {
          'principalAmount': 1,
          'currency': 'CRC',
          'shares': [
            {'participantId': 'p1', 'amount': 1},
          ],
        },
        writtenAt: DateTime.utc(2025, 12, 1),
        revision: 3,
      ),
    ]);

    final pull = await store.pull(afterRevision: 0);
    final row = pull.rows.singleWhere((r) => r.entityId == 'e1');
    expect(row.payload['principalAmount'], 100);
    expect((row.payload['shares'] as List).length, 2);
    expect(
      SyncEntityTypes.hogarStructured.contains(SyncEntityTypes.careTask),
      isTrue,
    );
  });
}
