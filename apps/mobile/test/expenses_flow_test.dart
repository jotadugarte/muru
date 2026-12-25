import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:muru_data/muru_data.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_mobile/expenses_flow.dart';
import 'package:muru_mobile/l10n/app_localizations.dart';

void main() {
  late MuruDatabase db;
  late ExpensesController controller;

  setUp(() async {
    db = MuruDatabase.memory();
    controller = ExpensesController(
      repo: CimientosRepository(db),
      actor: ParticipantId('p-exp'),
    );
  });

  tearDown(() async {
    await db.close();
  });

  testWidgets('[REQ-EXP-002] currency gate then shared expense total once', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: ExpensesHome(controller: controller),
      ),
    );
    await tester.tap(find.text('Open household'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save shared expense'));
    await tester.pumpAndSettle();
    expect(controller.status, 'need-currency');
    await tester.tap(find.text('Set household currency'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save shared expense'));
    await tester.pumpAndSettle();
    expect(controller.status, 'expense-saved-total-100');
    expect(controller.book.householdTotal(), 100);
  });
}
