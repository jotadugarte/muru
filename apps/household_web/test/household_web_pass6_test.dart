import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:muru_data/muru_data.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_household_web/app_bootstrap.dart';
import 'package:muru_mobile/household_file_sync.dart';

void main() {
  test('[REQ-AUTH-002] web bootstrap pushes session household pets after login', () {
    final src = File('lib/app_bootstrap.dart').readAsStringSync();
    expect(src, contains('pushPrimerProducto'));
    expect(src, contains('pushSaludCompleta'));
  });

  test('[REQ-DOC-007] web file cap follows the household plan, not always Free', () async {
    final api = FakeHouseholdFileApi();
    final boot = HouseholdWebBootstrap(fileApi: api);
    addTearDown(boot.db.close);
    await boot.repo.cachePlanCatalog([
      CachedPlanTier(
        tier: PlanTier.free,
        maxSeats: 2,
        maxFileSizeBytes: 10 * 1024 * 1024,
      ),
      CachedPlanTier(
        tier: PlanTier.family,
        maxSeats: 4,
        maxFileSizeBytes: 2 * 1024 * 1024,
      ),
    ]);
    boot.repo.assignHouseholdPlan(PlanTier.family);
    await boot.applyCatalogLimits();
    expect(boot.docs.limit.value, 2 * 1024 * 1024);
  });

  test('[REQ-WEB-001] HouseholdShell build stays within 60 lines', () {
    final src = File('lib/household_shell.dart').readAsStringSync();
    final start = src.indexOf('Widget build(BuildContext context)');
    expect(start, greaterThan(0));
    final brace = src.indexOf('{', start);
    var depth = 0;
    var end = brace;
    for (var i = brace; i < src.length; i++) {
      if (src[i] == '{') depth++;
      if (src[i] == '}') {
        depth--;
        if (depth == 0) {
          end = i;
          break;
        }
      }
    }
    expect(
      src.substring(start, end + 1).split('\n').length,
      lessThanOrEqualTo(60),
    );
  });
}
