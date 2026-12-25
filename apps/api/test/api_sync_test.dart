import 'package:muru_api/src/plan_catalog.dart';
import 'package:muru_api/src/sync_store.dart';
import 'package:postgres/postgres.dart';
import 'package:test/test.dart';

/// REQ-SYNC-001, REQ-PLAN-001, REQ-HOG-001 — Dart Frog API behaviours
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

  test('[REQ-ARCH-001] health reports ok', () async {
    expect(store.health(), 'ok');
  });

  test('upserts household and pulls by revision [REQ-HOG-001]', () async {
    final push = await store.push(rows: [
      SyncRow(
        entityType: 'household',
        entityId: 'h1',
        payload: {'ownerUserId': 'u1', 'name': 'Casa'},
        writtenAt: DateTime.utc(2026, 1, 1),
        revision: 1,
      ),
    ]);
    expect(push.accepted, 1);
    final pull = await store.pull(afterRevision: 0);
    expect(pull.rows, hasLength(1));
    expect(pull.rows.first.entityId, 'h1');
  });

  test('LWW keeps newer writtenAt [REQ-SYNC-001]', () async {
    await store.push(rows: [
      SyncRow(
        entityType: 'pet',
        entityId: 'pet1',
        payload: {'name': 'Old'},
        writtenAt: DateTime.utc(2026, 1, 1),
        revision: 1,
      ),
    ]);
    await store.push(rows: [
      SyncRow(
        entityType: 'pet',
        entityId: 'pet1',
        payload: {'name': 'New'},
        writtenAt: DateTime.utc(2026, 1, 2),
        revision: 2,
      ),
    ]);
    await store.push(rows: [
      SyncRow(
        entityType: 'pet',
        entityId: 'pet1',
        payload: {'name': 'Stale'},
        writtenAt: DateTime.utc(2025, 12, 1),
        revision: 3,
      ),
    ]);
    final pull = await store.pull(afterRevision: 0);
    final pet = pull.rows.singleWhere((r) => r.entityId == 'pet1');
    expect(pet.payload['name'], 'New');
  });

  test('plan catalog returns four configurable tiers [REQ-PLAN-001]', () {
    final catalog = PlanCatalogService.defaultCatalog();
    expect(catalog.tiers, hasLength(4));
    expect(catalog.tiers.map((t) => t.id).toSet(),
        {'free', 'family', 'familyAi', 'familyPlus'});
    expect(catalog.tiers.every((t) => t.maxSeats > 0), isTrue);
  });
}
