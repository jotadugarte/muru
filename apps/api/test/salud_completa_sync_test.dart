import 'package:muru_api/src/sync_store.dart';
import 'package:muru_sync_contracts/muru_sync_contracts.dart';
import 'package:postgres/postgres.dart';
import 'package:test/test.dart';

/// REQ-SYNC-003 — LWW for Salud completa structured entities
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

  test('[REQ-SYNC-003] LWW for weight_entry / clinical_note / lab_result / treatment_plan', () async {
    await store.push(rows: [
      SyncRow(
        entityType: SyncEntityTypes.weightEntry,
        entityId: 'w1',
        payload: {'value': 4.0, 'unit': 'kg'},
        writtenAt: DateTime.utc(2026, 1, 1),
        revision: 1,
      ),
      SyncRow(
        entityType: SyncEntityTypes.clinicalNote,
        entityId: 'n1',
        payload: {'body': 'old'},
        writtenAt: DateTime.utc(2026, 1, 1),
        revision: 1,
      ),
      SyncRow(
        entityType: SyncEntityTypes.labResult,
        entityId: 'lab1',
        payload: {'title': 'Old'},
        writtenAt: DateTime.utc(2026, 1, 1),
        revision: 1,
      ),
      SyncRow(
        entityType: SyncEntityTypes.treatmentPlan,
        entityId: 'tp1',
        payload: {'instructions': 'old'},
        writtenAt: DateTime.utc(2026, 1, 1),
        revision: 1,
      ),
    ]);
    await store.push(rows: [
      SyncRow(
        entityType: SyncEntityTypes.weightEntry,
        entityId: 'w1',
        payload: {'value': 5.0, 'unit': 'kg'},
        writtenAt: DateTime.utc(2026, 1, 3),
        revision: 2,
      ),
      SyncRow(
        entityType: SyncEntityTypes.clinicalNote,
        entityId: 'n1',
        payload: {'body': 'new'},
        writtenAt: DateTime.utc(2026, 1, 3),
        revision: 2,
      ),
      SyncRow(
        entityType: SyncEntityTypes.labResult,
        entityId: 'lab1',
        payload: {'title': 'New'},
        writtenAt: DateTime.utc(2026, 1, 3),
        revision: 2,
      ),
      SyncRow(
        entityType: SyncEntityTypes.treatmentPlan,
        entityId: 'tp1',
        payload: {'instructions': 'new'},
        writtenAt: DateTime.utc(2026, 1, 3),
        revision: 2,
      ),
    ]);
    await store.push(rows: [
      SyncRow(
        entityType: SyncEntityTypes.weightEntry,
        entityId: 'w1',
        payload: {'value': 1.0, 'unit': 'kg'},
        writtenAt: DateTime.utc(2025, 12, 1),
        revision: 3,
      ),
    ]);

    final pull = await store.pull(afterRevision: 0);
    expect(
      pull.rows.singleWhere((r) => r.entityId == 'w1').payload['value'],
      5.0,
    );
    expect(
      pull.rows.singleWhere((r) => r.entityId == 'n1').payload['body'],
      'new',
    );
    expect(
      pull.rows.singleWhere((r) => r.entityId == 'lab1').payload['title'],
      'New',
    );
    expect(
      pull.rows.singleWhere((r) => r.entityId == 'tp1').payload['instructions'],
      'new',
    );
    expect(
      SyncEntityTypes.saludCompletaStructured.contains(SyncEntityTypes.weightEntry),
      isTrue,
    );
    expect(
      SyncEntityTypes.neverSyncedBinary.contains('local_document_bytes'),
      isTrue,
    );
  });
}
