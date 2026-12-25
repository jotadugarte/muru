import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:muru_data/muru_data.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_mobile/document_backup_export_flow.dart';
import 'package:muru_mobile/l10n/app_localizations.dart';
import 'package:muru_mobile/main.dart';
import 'package:muru_mobile/primer_producto_flow.dart';

/// Pending #7 — root shell reaches Documents + Settings (code review fix 1)
void main() {
  testWidgets('[REQ-DOC-004] root opens Documents and Settings', (tester) async {
    final db = MuruDatabase.memory();
    addTearDown(db.close);
    final store = LocalDocumentStore(limit: StorageBytes(1000));
    final actor = ParticipantId('p-pp');
    final primer = PrimerProductoController(
      repo: CimientosRepository(db),
      calendarPush: ExternalCalendarPushService(
        google: InMemoryExternalCalendar(ExternalCalendarProvider.google),
        apple: InMemoryExternalCalendar(ExternalCalendarProvider.apple),
      ),
      documentStore: store,
    );
    final backup = DocumentBackupExportController(
      documentStore: store,
      actor: actor,
      householdParticipants: [actor],
      fileExists: (_) => false,
      bytesForPath: (_) => const [],
      share: (b, n) async => ShareOutcome.shared,
    );
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MuruRootHome(primer: primer, backup: backup),
      ),
    );
    expect(find.textContaining('Documents'), findsOneWidget);
    expect(find.textContaining('Settings'), findsOneWidget);
    await tester.tap(find.textContaining('Documents'));
    await tester.pumpAndSettle();
    expect(find.textContaining('every device'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Settings'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Backup'), findsWidgets);
  });
}
