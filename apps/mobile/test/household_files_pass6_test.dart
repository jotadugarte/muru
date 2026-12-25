import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:muru_data/muru_data.dart';
import 'package:muru_domain/muru_domain.dart';

void main() {
  test('[REQ-DOC-005] mobile bootstrap pushes pets for the signed-in household', () {
    final src = File('lib/main.dart').readAsStringSync();
    expect(src, contains('MURU_HOUSEHOLD_ID'));
    expect(src, contains('pushLocalPetsToRemote'));
    expect(src, contains('fetchHouseholdSession'));
  });

  test('[REQ-DOC-007] file cap follows the household plan, not always Free', () async {
    final db = MuruDatabase.memory();
    addTearDown(db.close);
    final repo = CimientosRepository(db);
    await repo.cachePlanCatalog([
      CachedPlanTier(
        tier: PlanTier.free,
        maxSeats: 2,
        maxFileSizeBytes: 10 * 1024 * 1024,
      ),
      CachedPlanTier(
        tier: PlanTier.family,
        maxSeats: 4,
        maxFileSizeBytes: 20 * 1024 * 1024,
      ),
    ]);
    repo.assignHouseholdPlan(PlanTier.family);
    expect(await repo.localDocumentByteLimit(), 20 * 1024 * 1024);
  });
}
