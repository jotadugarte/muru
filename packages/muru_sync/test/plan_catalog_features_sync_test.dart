import 'package:muru_data/muru_data.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_sync/muru_sync.dart';
import 'package:test/test.dart';

/// REQ-PLAN-001…003 / FC-C1 — catalog parse + stale snapshot
void main() {
  test('[REQ-PLAN-001] rejects catalog JSON missing required limit fields', () {
    expect(
      () => PlanCatalogJsonParser.parse({
        'tiers': [
          {
            'id': 'free',
            'maxSeats': 2,
            'features': {'ai': false, 'plusPermissions': false},
          },
        ],
      }),
      throwsA(isA<FormatException>()),
    );
  });

  test('[REQ-PLAN-002] parses API catalog JSON into CachedPlanTier with features', () {
    final tiers = PlanCatalogJsonParser.parse({
      'tiers': [
        {
          'id': 'free',
          'maxSeats': 2,
          'maxLocalDocumentBytes': 100,
          'maxPets': 2,
          'features': {'ai': false, 'plusPermissions': false, 'pets': true},
        },
        {
          'id': 'familyPlus',
          'maxSeats': 6,
          'maxLocalDocumentBytes': 200,
          'maxPets': 6,
          'features': {'ai': true, 'plusPermissions': true},
        },
      ],
    });
    expect(tiers, hasLength(2));
    expect(tiers.first.maxPets, 2);
    expect(tiers.first.features.containsKey('pets'), isFalse);
    expect(tiers.last.features['ai'], isTrue);
  });

  test('[REQ-PLAN-001] FC-C1 retains features snapshot when catalog fetch fails', () async {
    final db = MuruDatabase.memory();
    final repo = CimientosRepository(db);
    final api = FakeSyncApi();
    final client = SyncClient(repo: repo, api: api);

    await client.syncPlanCatalog();
    var cached = await repo.cachedPlanCatalog();
    expect(cached.first.features.containsKey('ai'), isTrue);
    final before = cached.first.features['ai'];

    api.failCatalog = true;
    await client.syncPlanCatalog();
    cached = await repo.cachedPlanCatalog();
    expect(cached.first.features['ai'], before);
    expect(cached.first.maxPets, greaterThan(0));
    await db.close();
  });
}
