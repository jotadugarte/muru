import 'package:flutter_test/flutter_test.dart';
import 'package:muru_data/muru_data.dart';
import 'package:muru_mobile/household_bootstrap.dart';
import 'package:muru_mobile/main.dart';

void main() {
  testWidgets('[REQ-ARCH-001] Müru smoke app loads', (tester) async {
    final db = MuruDatabase.memory();
    addTearDown(db.close);
    await tester.pumpWidget(
      MuruSmokeApp(bootstrap: HouseholdBootstrap(CimientosRepository(db))),
    );
    expect(find.text('Müru'), findsOneWidget);
  });
}
