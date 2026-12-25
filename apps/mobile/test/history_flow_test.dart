import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_mobile/history_flow.dart';
import 'package:muru_mobile/l10n/app_localizations.dart';

void main() {
  testWidgets('[REQ-HIST-001] default feed and clinical filter + shortcuts', (tester) async {
    final controller = HistoryController(
      feed: HouseholdHistoryFeed(
        incidents: [
          Incident(
            id: IncidentId('i1'),
            petId: PetId('a'),
            author: ParticipantId('p1'),
            kind: IncidentKindCode.vomit,
            occurredAt: DateTime.utc(2026, 12, 12),
          ),
        ],
        clinicalNotes: [
          ClinicalNote(
            id: ClinicalNoteId('n1'),
            petId: PetId('a'),
            author: ParticipantId('p1'),
            label: ClinicalNoteLabel.note,
            body: 'note',
            recordedAt: DateTime.utc(2026, 12, 11),
          ),
        ],
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: HistoryHome(controller: controller),
      ),
    );
    expect(find.text('Müru · History'), findsOneWidget);
    expect(find.textContaining('Entries: 1'), findsOneWidget);
    await tester.tap(find.text('Clinical filter'));
    await tester.pumpAndSettle();
    expect(controller.status, 'clinical-on');
    expect(controller.entries().length, 1);
    expect(controller.entries().single.sourceKind, HistorySourceKind.clinicalNote);
    await tester.tap(find.text('Open weight'));
    await tester.pumpAndSettle();
    expect(controller.lastShortcut, 'salud/weight');
  });
}
