import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:muru_admin/admin_api.dart';
import 'package:muru_admin/catalog_console.dart';

/// REQ-ADMIN-001 / REQ-PLAN-002 — successful catalog save
void main() {
  testWidgets('login then save free tier flags and lower maxPets', (tester) async {
    final api = FakeAdminApiClient();
    final controller = CatalogConsoleController(api: api);
    await tester.pumpWidget(AdminApp(controller: controller));

    await tester.enterText(find.byType(TextField).at(1), 'correct-horse');
    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();
    expect(find.text('Status: logged-in'), findsOneWidget);
    expect(find.text('free'), findsOneWidget);

    final aiSwitch = find.widgetWithText(SwitchListTile, 'ai').first;
    await tester.tap(aiSwitch);
    await tester.pumpAndSettle();

    // free tier editors: seats(0), pets(1), bytes(2) then next tiers…
    await tester.enterText(find.byType(TextField).at(1), '1');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save free'));
    await tester.pumpAndSettle();
    expect(find.text('Status: saved-free'), findsOneWidget);
    final free = api.tiers.firstWhere((t) => t.id == 'free');
    expect(free.ai, isTrue);
    expect(free.maxPets, 1);
  });
}
