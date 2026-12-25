import 'package:flutter_test/flutter_test.dart';
import 'package:muru_data/muru_data.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_household_web/app_bootstrap.dart';
import 'package:muru_mobile/household_file_sync.dart';
import 'package:muru_sync/muru_sync.dart';

class _RaisedCapApi extends FakeSyncApi {
  @override
  Future<List<CachedPlanTier>> fetchCatalog() async => [
        CachedPlanTier(
          tier: PlanTier.free,
          maxSeats: 2,
          maxFileSizeBytes: 10 * 1024 * 1024,
        ),
      ];
}

void main() {
  test('[REQ-DOC-007] web catalog refresh reapplies the household file cap', () async {
    final api = FakeHouseholdFileApi();
    final boot = HouseholdWebBootstrap(
      fileApi: api,
      syncApi: _RaisedCapApi(),
    );
    addTearDown(boot.db.close);
    await boot.repo.cachePlanCatalog([
      CachedPlanTier(
        tier: PlanTier.free,
        maxSeats: 2,
        maxFileSizeBytes: 4,
      ),
    ]);
    await boot.applyCatalogLimits();
    expect(boot.webFiles.upload.maxFileSizeBytes.value, 4);
    await boot.softGate.refreshCatalog();
    expect(boot.docs.limit.value, 10 * 1024 * 1024);
    expect(boot.webFiles.upload.maxFileSizeBytes.value, 10 * 1024 * 1024);
  });
}
