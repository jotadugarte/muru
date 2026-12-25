import 'package:flutter_test/flutter_test.dart';
import 'package:muru_data/muru_data.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_mobile/household_bootstrap.dart';

/// REQ-HOG-001 — Flutter smoke: create local owner+household
void main() {
  testWidgets('[REQ-HOG-001] app loads and creates local owner household', (tester) async {
    final db = MuruDatabase.memory();
    addTearDown(db.close);
    final bootstrap = HouseholdBootstrap(CimientosRepository(db));

    await tester.pumpWidget(MuruSmokeApp(bootstrap: bootstrap));
    expect(find.text('Müru'), findsOneWidget);

    await tester.tap(find.text('Create household'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Household h-smoke'), findsOneWidget);
    expect(find.textContaining('Owner u-smoke'), findsOneWidget);

    final loaded = await bootstrap.repo.getHousehold(HouseholdId('h-smoke'));
    expect(loaded?.ownerUserId.value, 'u-smoke');
  });
}
