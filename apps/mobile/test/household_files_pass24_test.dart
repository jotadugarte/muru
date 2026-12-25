import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:muru_data/muru_data.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_mobile/document_backup_export_flow.dart';
import 'package:muru_mobile/household_file_sync.dart';
import 'package:muru_mobile/household_screen_files.dart';
import 'package:muru_mobile/l10n/app_localizations.dart';
import 'package:muru_mobile/primer_producto_flow.dart';
import 'package:muru_mobile/salud_completa_flow.dart';

void main() {
  test('[REQ-DOC-005] health document metadata does not persist a /docs/ path', () async {
    final db = MuruDatabase.memory();
    addTearDown(db.close);
    final api = FakeHouseholdFileApi();
    final store = LocalDocumentStore(limit: StorageBytes(10 * 1024 * 1024));
    final files = HouseholdFileMobileClient(
      api: api,
      store: store,
      upload: HouseholdDocumentUpload(
        maxFileSizeBytes: StorageBytes(10 * 1024 * 1024),
        heicConverter: FakeHeicConverter(jpegBytes: const [1, 2, 3]),
      ),
    );
    final repo = CimientosRepository(db);
    final salud = SaludCompletaController(
      repo: repo,
      roster: PetRoster(householdId: HouseholdId('h-sc'), maxActivePets: 3),
      actor: ParticipantId('p-sc'),
      documentStore: store,
      householdFiles: MobileHouseholdScreenFiles(files),
    );
    await salud.ensurePet(archived: false);
    await salud.addHealthDoc();
    final rows = await db.select(db.localDocumentRows).get();
    expect(rows, isNotEmpty);
    expect(rows.single.path.startsWith('/docs/'), isFalse);
    expect(rows.single.path, isEmpty);
  });

  testWidgets('[REQ-DOC-003] Documents can export a pet ZIP after a pet is saved',
      (tester) async {
    final db = MuruDatabase.memory();
    addTearDown(db.close);
    final repo = CimientosRepository(db);
    final store = LocalDocumentStore(limit: StorageBytes(10 * 1024 * 1024));
    final primer = PrimerProductoController(
      repo: repo,
      calendarPush: ExternalCalendarPushService(
        google: InMemoryExternalCalendar(ExternalCalendarProvider.google),
        apple: InMemoryExternalCalendar(ExternalCalendarProvider.apple),
      ),
      documentStore: store,
    );
    await primer.saveFullProfile(name: 'Luna', species: 'cat');
    final backup = DocumentBackupExportController(
      documentStore: store,
      actor: ParticipantId('p-pp'),
      householdParticipants: [ParticipantId('p-pp')],
      petIds: const [],
      fileExists: (_) => false,
      bytesForPath: (_) => const [],
      share: (bytes, name) async => ShareOutcome.shared,
      repo: repo,
    );
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: DocumentsBackupHome(controller: backup),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Export this pet'), findsWidgets);
    expect(find.textContaining('pet-pp'), findsWidgets);
  });
}
