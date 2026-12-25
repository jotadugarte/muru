import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:muru_data/muru_data.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_mobile/care_tasks_flow.dart';
import 'package:muru_mobile/l10n/app_localizations.dart';

void main() {
  late MuruDatabase db;
  late CareTasksController controller;

  setUp(() async {
    db = MuruDatabase.memory();
    controller = CareTasksController(
      repo: CimientosRepository(db),
      roster: PetRoster(householdId: HouseholdId('h-care'), maxActivePets: 3),
      actor: ParticipantId('p-care'),
    );
  });

  tearDown(() async {
    await db.close();
  });

  Future<void> pumpHome(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: CareTasksHome(controller: controller),
      ),
    );
  }

  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    await tester.scrollUntilVisible(
      finder,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('[REQ-CARE-001] complete care task with attribution', (tester) async {
    await pumpHome(tester);
    expect(find.text('Müru · Care tasks'), findsOneWidget);
    await tapVisible(tester, find.text('Open active pet'));
    expect(controller.status, 'pet-ready');
    await tapVisible(tester, find.text('Complete care task'));
    expect(controller.status, 'care-completed');
    expect(
      controller.book.latestCompletion(CareTaskId('task-1'))!.completedBy.value,
      'p-care',
    );
  });

  testWidgets('[REQ-CARE-002] archived pet rejects care write', (tester) async {
    await pumpHome(tester);
    await tapVisible(tester, find.text('Open archived pet'));
    expect(controller.status, 'pet-archived');
    await tapVisible(tester, find.text('Complete care task'));
    expect(controller.status, 'care-readonly');
  });
}
