import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:muru_data/muru_data.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_mobile/incidents_flow.dart';
import 'package:muru_mobile/l10n/app_localizations.dart';

/// REQ-INC-004 — feeding didNotEat optional incident prompt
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
    await tester.scrollUntilVisible(
      finder,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('[REQ-INC-004] accept creates did_not_eat incident; decline leaves feeding only',
      (tester) async {
    await pumpHome(tester);
    await tapVisible(tester, find.text('Open active pet'));

    await tapVisible(tester, find.text('Mark did not eat'));
    expect(controller.status, 'feeding-prompt');
    expect(find.textContaining('Also log as an incident'), findsOneWidget);

    await tapVisible(tester, find.text('No thanks'));
    expect(controller.status, 'feeding-only');
    expect(controller.book.forPet(PetId('pet-inc')), isEmpty);

    await tapVisible(tester, find.text('Mark did not eat'));
    await tapVisible(tester, find.text('Yes, log incident'));
    expect(controller.status, 'incident-from-feeding');
    expect(
      controller.book.forPet(PetId('pet-inc')).single.kind,
      IncidentKindCode.didNotEat,
    );
  });
}
