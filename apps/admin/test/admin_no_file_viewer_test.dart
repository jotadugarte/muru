import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:muru_admin/admin_api.dart';
import 'package:muru_admin/catalog_console.dart';

/// REQ-ADMIN-002 / OS-10
void main() {
  testWidgets('[REQ-ADMIN-002] admin catalog has no household file viewer', (tester) async {
    final api = FakeAdminApiClient();
    final controller = CatalogConsoleController(api: api);
    await tester.pumpWidget(AdminApp(controller: controller));
    await tester.enterText(find.byType(TextField).at(1), 'correct-horse');
    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();
    expect(find.text('maxFileSizeBytes'), findsWidgets);
    expect(find.textContaining('Download file'), findsNothing);
    expect(find.textContaining('View household file'), findsNothing);
    expect(find.textContaining('Open document'), findsNothing);
    expect(find.byKey(const Key('household-file-viewer')), findsNothing);
  });
}
