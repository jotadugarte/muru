import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:muru_admin/admin_api.dart';
import 'package:muru_admin/catalog_console.dart';

/// REQ-ADMIN-001 — login failure path
void main() {
  testWidgets('[REQ-ADMIN-001] rejects wrong password', (tester) async {
    final controller = CatalogConsoleController(api: FakeAdminApiClient());
    await tester.pumpWidget(AdminApp(controller: controller));

    await tester.enterText(
      find.byType(TextField).at(1),
      'wrong-password',
    );
    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();
    expect(find.text('Status: login-failed'), findsOneWidget);
  });
}
