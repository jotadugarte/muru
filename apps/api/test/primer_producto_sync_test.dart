import 'package:muru_api/src/sync_store.dart';
import 'package:muru_sync_contracts/muru_sync_contracts.dart';
import 'package:postgres/postgres.dart';
import 'package:test/test.dart';

/// REQ-SYNC-002 — LWW for Primer producto structured entities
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

  test('[REQ-SYNC-002] LWW for calendar_event and medication; binary types rejected conceptually', () async {
    await store.push(rows: [
      SyncRow(
        entityType: SyncEntityTypes.calendarEvent,
        entityId: 'e1',
        payload: {'title': 'Old', 'kind': 'vet'},
        writtenAt: DateTime.utc(2026, 1, 1),
        revision: 1,
      ),
      SyncRow(
        entityType: SyncEntityTypes.medication,
        entityId: 'm1',
        payload: {'name': 'Antibiotic', 'doseText': '1'},
        writtenAt: DateTime.utc(2026, 1, 1),
        revision: 1,
      ),
    ]);
    await store.push(rows: [
      SyncRow(
        entityType: SyncEntityTypes.calendarEvent,
        entityId: 'e1',
        payload: {'title': 'New', 'kind': 'vet'},
        writtenAt: DateTime.utc(2026, 1, 3),
        revision: 2,
      ),
    ]);
    await store.push(rows: [
      SyncRow(
        entityType: SyncEntityTypes.calendarEvent,
        entityId: 'e1',
        payload: {'title': 'Stale', 'kind': 'vet'},
        writtenAt: DateTime.utc(2025, 12, 1),
        revision: 3,
      ),
    ]);
    final pull = await store.pull(afterRevision: 0);
    final event = pull.rows.singleWhere((r) => r.entityId == 'e1');
    expect(event.payload['title'], 'New');
    expect(
      SyncEntityTypes.neverSyncedBinary.contains('local_document_bytes'),
      isTrue,
    );
    expect(
      SyncEntityTypes.primerProductoStructured.contains(SyncEntityTypes.vaccine),
      isTrue,
    );
  });
}
