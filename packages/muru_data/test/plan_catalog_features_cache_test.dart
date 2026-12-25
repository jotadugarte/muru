import 'package:muru_data/muru_data.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:test/test.dart';

/// REQ-PLAN-002 / REQ-PLAN-003 — cache features + maxPets
void main() {
  test('[REQ-PLAN-002] persists features map and maxPets in plan_catalog_cache', () async {
    final db = MuruDatabase.memory();
    final repo = CimientosRepository(db);
    await repo.cachePlanCatalog([
      CachedPlanTier(
        tier: PlanTier.familyAi,
        maxSeats: 4,
        maxLocalDocumentBytes: 1024,
        maxPets: 3,
        features: const {'ai': true, 'plusPermissions': false},
      ),
    ]);
    final cached = await repo.cachedPlanCatalog();
    expect(cached, hasLength(1));
    expect(cached.first.maxPets, 3);
    expect(cached.first.features['ai'], isTrue);
    expect(cached.first.features['plusPermissions'], isFalse);
    expect(
      cached.first.entitlements().isEnabled(FeatureFlagKey.ai),
      isTrue,
    );
    expect(await repo.maxPetsFromCache(tier: PlanTier.familyAi), 3);
    await db.close();
  });
}
