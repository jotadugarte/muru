import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:muru_data/muru_data.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_mobile/salud_completa_flow.dart';

/// REQ-SAL-002…008 — Salud completa Flutter non-layout flow
void main() {
  late MuruDatabase db;
  late SaludCompletaController controller;

  setUp(() async {
    db = MuruDatabase.memory();
    controller = SaludCompletaController(
      repo: CimientosRepository(db),
      documentStore: LocalDocumentStore(limit: StorageBytes(1000)),
      roster: PetRoster(householdId: HouseholdId('h-sc'), maxActivePets: 3),
      actor: ParticipantId('p-sc'),
    );
  });

  tearDown(() async {
    await db.close();
  });

  testWidgets('[REQ-HIST-001] weight + history + notes/labs/plans + health vault', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(home: SaludCompletaHome(controller: controller)),
    );
    expect(find.textContaining('Salud completa'), findsOneWidget);
    expect(find.textContaining('never diagnoses'), findsOneWidget);

    await tester.ensureVisible(find.text('Open active pet'));
    await tester.tap(find.text('Open active pet'));
    await tester.pumpAndSettle();
    expect(controller.status, 'pet-ready');
    await tester.scrollUntilVisible(
      find.textContaining('Status: pet-ready'),
      80,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.textContaining('Status: pet-ready'), findsOneWidget);

    await tester.ensureVisible(find.text('Add weight'));
    await tester.tap(find.text('Add weight'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Status: weight-saved'),
      80,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Status: weight-saved'), findsOneWidget);
    expect(controller.chartPoints(), isNotEmpty);

    await tester.ensureVisible(find.text('Save med history'));
    await tester.tap(find.text('Save med history'));
    await tester.pumpAndSettle();
    expect(controller.activeMeds().length, 1);

    await tester.ensureVisible(find.text('Add clinical note'));
    await tester.tap(find.text('Add clinical note'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Status: note-saved'),
      80,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Status: note-saved'), findsOneWidget);

    await tester.ensureVisible(find.text('Add lab result'));
    await tester.tap(find.text('Add lab result'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Status: lab-saved'),
      80,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Status: lab-saved'), findsOneWidget);

    await tester.ensureVisible(find.text('Add treatment plan'));
    await tester.tap(find.text('Add treatment plan'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Status: plan-saved'),
      80,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Status: plan-saved'), findsOneWidget);

    await tester.ensureVisible(find.text('Add health vault doc'));
    await tester.tap(find.text('Add health vault doc'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Status: health-doc-saved'),
      80,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Status: health-doc-saved'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Health vault: 1'),
      80,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Health vault: 1'), findsOneWidget);
  });

  testWidgets('[REQ-PET-003] archived pet Salud writes are rejected', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: SaludCompletaHome(controller: controller)),
    );
    await tester.ensureVisible(find.text('Open archived pet'));
    await tester.tap(find.text('Open archived pet'));
    await tester.pumpAndSettle();
    expect(controller.status, 'pet-archived');
    expect(controller.roster.isArchived(PetId('pet-sc')), isTrue);
    await tester.ensureVisible(find.text('Add weight'));
    await tester.tap(find.text('Add weight'));
    await tester.pumpAndSettle();
    expect(controller.status, 'salud-readonly');
    await tester.scrollUntilVisible(
      find.textContaining('Status: salud-readonly'),
      80,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.textContaining('Status: salud-readonly'), findsOneWidget);
  });
}
