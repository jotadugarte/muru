import 'package:muru_api/src/sync_store.dart';
import 'package:muru_sync_contracts/muru_sync_contracts.dart';
import 'package:postgres/postgres.dart';
import 'package:test/test.dart';

/// REQ-SYNC-004 — LWW for Incident structured entities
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

  test('[REQ-SYNC-004] LWW for incident kind wire + clinicalNoteId', () async {
    await store.push(rows: [
      SyncRow(
        entityType: SyncEntityTypes.incident,
        entityId: 'inc1',
        payload: {
          'kind': 'vomit',
          'severity': 'mild',
          'clinicalNoteId': 'n1',
        },
        writtenAt: DateTime.utc(2026, 1, 1),
        revision: 1,
      ),
    ]);
    await store.push(rows: [
      SyncRow(
        entityType: SyncEntityTypes.incident,
        entityId: 'inc1',
        payload: {
          'kind': 'vomit',
          'severity': 'severe',
          'clinicalNoteId': 'n2',
        },
        writtenAt: DateTime.utc(2026, 1, 3),
        revision: 2,
      ),
    ]);
    await store.push(rows: [
      SyncRow(
        entityType: SyncEntityTypes.incident,
        entityId: 'inc1',
        payload: {
          'kind': 'vomit',
          'severity': 'moderate',
          'clinicalNoteId': 'stale',
        },
        writtenAt: DateTime.utc(2025, 12, 1),
        revision: 3,
      ),
    ]);

    final pull = await store.pull(afterRevision: 0);
    final row = pull.rows.singleWhere((r) => r.entityId == 'inc1');
    expect(row.payload['severity'], 'severe');
    expect(row.payload['clinicalNoteId'], 'n2');
    expect(row.payload['kind'], 'vomit');
    expect(
      SyncEntityTypes.incidentsStructured.contains(SyncEntityTypes.incident),
      isTrue,
    );
    expect(
      SyncEntityTypes.neverSyncedBinary.contains('local_document_bytes'),
      isTrue,
    );
  });
}
