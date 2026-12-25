import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:muru_data/muru_data.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_mobile/primer_producto_flow.dart';

/// REQ-PET-002, REQ-FEED-001, REQ-CAL-003, REQ-SAL-001, REQ-DOC-001
void main() {
  late MuruDatabase db;
  late PrimerProductoController controller;

  setUp(() async {
    db = MuruDatabase.memory();
    final google = InMemoryExternalCalendar(ExternalCalendarProvider.google);
    final apple = InMemoryExternalCalendar(ExternalCalendarProvider.apple);
    controller = PrimerProductoController(
      repo: CimientosRepository(db),
      calendarPush: ExternalCalendarPushService(google: google, apple: apple),
      documentStore: LocalDocumentStore(limit: StorageBytes(1000)),
    );
  });

  tearDown(() async {
    await db.close();
  });

  testWidgets('[REQ-FEED-001] profile + feeding + calendar + salud + docs flow', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: PrimerProductoHome(controller: controller)),
    );
    expect(find.textContaining('Primer producto'), findsOneWidget);

    await tester.tap(find.text('Save profile'));
    await tester.pumpAndSettle();
    expect(find.text('Status: profile-saved'), findsOneWidget);

    await tester.tap(find.text('Add morning feeding'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mark ate all'));
    await tester.pumpAndSettle();
    expect(find.text('Status: feeding-ateAll'), findsOneWidget);

    await tester.tap(find.text('Add vet + push calendars'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Google id:'), findsOneWidget);

    await tester.tap(find.text('Complete calendar in-app'));
    await tester.pumpAndSettle();
    expect(find.text('Status: calendar-done'), findsOneWidget);

    await tester.tap(find.text('Save minimal Salud'));
    await tester.pumpAndSettle();
    expect(find.text('Status: salud-saved'), findsOneWidget);

    await tester.tap(find.text('Add local PDF'));
    await tester.pumpAndSettle();
    expect(find.text('Status: doc-saved'), findsOneWidget);

    final logs =
        await controller.repo.feedingLogsFor(FeedingScheduleId('feed-morning'));
    expect(logs.single.outcome, FeedingOutcome.ateAll);
    final meds = await controller.repo.medicationsFor(PetId('pet-pp'));
    expect(meds, hasLength(1));
  });
}
