import 'package:flutter_test/flutter_test.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_household_web/app_bootstrap.dart';
import 'package:muru_sync/muru_sync.dart';

void main() {
  test('[REQ-SYNC-001] web Primer pets sync under the signed-in household', () async {
    final syncApi = FakeSyncApi();
    final boot = HouseholdWebBootstrap(
      syncApi: syncApi,
      householdId: HouseholdId('h-session'),
    );
    addTearDown(boot.db.close);
    await boot.primer.saveFullProfile(name: 'Luna', species: 'cat');
    await boot.pushSessionPets();
    final petRows = [
      for (final row in syncApi.pushed)
        if (row['entityType'] == 'pet' && row['entityId'] == 'pet-pp') row,
    ];
    expect(petRows, isNotEmpty);
    final payload = Map<String, Object?>.from(petRows.last['payload']! as Map);
    expect(payload['householdId'], 'h-session');
  });
}
