import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:muru_data/muru_data.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_mobile/incidents_flow.dart';
import 'package:muru_mobile/l10n/app_localizations.dart';

/// REQ-INC-001…005 — Incidents Flutter non-layout flow
void main() {
  late MuruDatabase db;
  late IncidentsController controller;

  setUp(() async {
    db = MuruDatabase.memory();
    controller = IncidentsController(
      repo: CimientosRepository(db),
      roster: PetRoster(householdId: HouseholdId('h-inc'), maxActivePets: 3),
      actor: ParticipantId('p-inc'),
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
        home: IncidentsHome(controller: controller),
      ),
    );
  }

  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    await tester.scrollUntilVisible(finder, 200, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('[REQ-INC-001] quick save + advanced + Salud checkbox', (tester) async {
    await pumpHome(tester);
    expect(find.text('Müru · Incidents'), findsOneWidget);
    expect(find.textContaining('never diagnoses'), findsOneWidget);

    await tapVisible(tester, find.text('Open active pet'));
    expect(controller.status, 'pet-ready');

    await tapVisible(tester, find.text('Vomit'));
    await tapVisible(tester, find.text('More information'));
    expect(controller.status, 'advanced-open');
    expect(controller.advancedOpen, isTrue);

    await tapVisible(tester, find.text('Quick save'));
    expect(controller.status, 'incident-saved');
    expect(controller.book.forPet(PetId('pet-inc')), isNotEmpty);

    await tapVisible(tester, find.text('Also save to Salud'));
    expect(controller.alsoSaveToSalud, isTrue);
    await tapVisible(tester, find.text('Quick save'));
    expect(controller.status, 'incident-saved-with-salud');
  });

  testWidgets('[REQ-INC-001] archived pet rejects incident write', (tester) async {
    await pumpHome(tester);
    await tapVisible(tester, find.text('Open archived pet'));
    expect(controller.status, 'pet-archived');
    await tapVisible(tester, find.text('Quick save'));
    expect(controller.status, 'incident-readonly');
  });

  testWidgets('[REQ-INC-001] other without note is rejected (no sentinel)', (tester) async {
    await pumpHome(tester);
    await tapVisible(tester, find.text('Open active pet'));
    await tapVisible(tester, find.text('Other'));
    await tapVisible(tester, find.text('Quick save'));
    expect(controller.status, 'need-other-note');
    expect(controller.book.forPet(PetId('pet-inc')), isEmpty);
  });
}
