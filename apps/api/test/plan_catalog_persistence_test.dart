import 'package:muru_api/src/sync_store.dart';
import 'package:postgres/postgres.dart';
import 'package:test/test.dart';

/// REQ-PLAN-001 / REQ-PLAN-002 — Postgres catalog seed + public read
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

  test('seeds four tiers from defaults and reads from DB [REQ-PLAN-002]', () async {
    final catalog = await store.catalog();
    expect(catalog.tiers, hasLength(4));
    expect(
      catalog.tiers.map((t) => t.id).toSet(),
      {'free', 'family', 'familyAi', 'familyPlus'},
    );
    for (final tier in catalog.tiers) {
      expect(tier.maxSeats, greaterThan(0));
      expect(tier.maxLocalDocumentBytes, greaterThan(0));
      expect(tier.maxPets, greaterThan(0));
      expect(tier.features.containsKey('pets'), isFalse);
      expect(tier.features.keys.toSet(), {'ai', 'plusPermissions'});
    }
  });

  test('public catalog read does not require AdminUser session [REQ-PLAN-002]',
      () async {
    // Reading catalog uses no admin token — just DB seed.
    final catalog = await store.planCatalog.readCatalog();
    expect(catalog.tiers, isNotEmpty);
  });
}
