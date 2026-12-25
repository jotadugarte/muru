import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:muru_data/muru_data.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_mobile/feature_soft_gate_flow.dart';
import 'package:muru_sync/muru_sync.dart';

/// REQ-PLAN-004 — mobile soft-gate for keyed features
void main() {
  late MuruDatabase db;
  late FeatureSoftGateController controller;
  late FakeSyncApi api;

  setUp(() async {
    db = MuruDatabase.memory();
    final repo = CimientosRepository(db);
    api = FakeSyncApi();
    controller = FeatureSoftGateController(
      repo: repo,
      sync: SyncClient(repo: repo, api: api),
      householdTier: PlanTier.free,
    );
  });

  tearDown(() async {
    await db.close();
  });

  testWidgets('[REQ-PLAN-004] AI soft-gated on free; Plus gated; data retained', (tester) async {
    await controller.refreshCatalog();
    await tester.pumpWidget(
      MaterialApp(home: FeatureSoftGateHome(controller: controller)),
    );
    expect(find.text('Feature soft-gate'), findsOneWidget);

    await tester.tap(find.text('Open AI'));
    await tester.pumpAndSettle();
    expect(find.text('Status: soft-gated-ai'), findsOneWidget);
    expect(
      controller.retained.payloadFor(FeatureFlagKey.ai),
      'payload-ai',
    );

    await tester.tap(find.text('Open Plus permissions'));
    await tester.pumpAndSettle();
    expect(find.text('Status: soft-gated-plusPermissions'), findsOneWidget);

    // Flip free tier AI on via a fresh catalog push then refresh.
    await controller.repo.cachePlanCatalog([
      CachedPlanTier(
        tier: PlanTier.free,
        maxSeats: 2,
        maxPets: 2,
        features: const {'ai': true, 'plusPermissions': false},
      ),
    ]);
    await tester.tap(find.text('Open AI'));
    await tester.pumpAndSettle();
    expect(find.text('Status: entered-ai'), findsOneWidget);
    expect(
      controller.retained.payloadFor(FeatureFlagKey.ai),
      'payload-ai',
    );
  });
}
