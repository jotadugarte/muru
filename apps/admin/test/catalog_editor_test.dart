import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:muru_admin/admin_api.dart';
import 'package:muru_admin/catalog_console.dart';

/// REQ-ADMIN-001 / REQ-PLAN-002 — successful catalog save
void main() {
  testWidgets('[REQ-AUTH-002] login then save free tier flags and lower maxPets', (tester) async {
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
    await tester.scrollUntilVisible(
      find.text('Save free'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save free'));
    await tester.pumpAndSettle();
    expect(controller.status, 'saved-free');
    final free = api.tiers.firstWhere((t) => t.id == 'free');
    expect(free.ai, isTrue);
    expect(free.maxPets, 1);
    expect(free.maxFileSizeBytes, 10 * 1024 * 1024);
    expect(free.uploadPaceFiles, 20);
  });

  test('[REQ-PLAN-002] admin _tierEditor stays within the 60-line function limit', () {
    final src = File('lib/catalog_console.dart').readAsStringSync();
    final start = src.indexOf('Widget _tierEditor(AdminTierDraft tier) {');
    expect(start, greaterThanOrEqualTo(0));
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
