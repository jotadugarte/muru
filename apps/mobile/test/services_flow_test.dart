import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:muru_data/muru_data.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_mobile/l10n/app_localizations.dart';
import 'package:muru_mobile/services_flow.dart';

void main() {
  late MuruDatabase db;
  late ServicesController controller;

  setUp(() async {
    db = MuruDatabase.memory();
    controller = ServicesController(
      repo: CimientosRepository(db),
      actor: ParticipantId('p-svc'),
    );
  });

  tearDown(() async {
    await db.close();
  });

  testWidgets('[REQ-SVC-001] contact appointment outbound url; no marketplace', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: ServicesHome(controller: controller),
      ),
    );
    expect(find.textContaining('no in-app booking'), findsOneWidget);
    await tester.tap(find.text('Open household'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save contact'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open booking URL'));
    await tester.pumpAndSettle();
    expect(controller.lastOutboundUrl, 'https://vet.example/book');
    await tester.tap(find.text('Save appointment'));
    await tester.pumpAndSettle();
    expect(controller.status, 'appointment-saved');
    await tester.tap(find.text('Attempt in-app booking'));
    await tester.pumpAndSettle();
    expect(controller.status, 'no-marketplace');
  });
}
