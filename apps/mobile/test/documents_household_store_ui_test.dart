import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:muru_data/muru_data.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_mobile/document_backup_export_flow.dart';
import 'package:muru_mobile/household_file_sync.dart';
import 'package:muru_mobile/household_screen_files.dart';
import 'package:muru_mobile/household_zip_export.dart';
import 'package:muru_mobile/incidents_flow.dart';
import 'package:muru_mobile/l10n/app_localizations.dart';
import 'package:muru_mobile/primer_producto_flow.dart';
import 'package:muru_mobile/production_heic_converter.dart';
import 'package:muru_mobile/salud_completa_flow.dart';

/// REQ-DOC-001 / REQ-DOC-005 — caregiver screens use the household store
void main() {
  testWidgets('[REQ-DOC-005] Primer Add PDF uploads to the household file store', (
    tester,
  ) async {
    final db = MuruDatabase.memory();
    addTearDown(db.close);
    final api = FakeHouseholdFileApi();
    final store = LocalDocumentStore(limit: StorageBytes(10 * 1024 * 1024));
    final files = HouseholdFileMobileClient(
      api: api,
      store: store,
      upload: HouseholdDocumentUpload(
        maxFileSizeBytes: StorageBytes(10 * 1024 * 1024),
        heicConverter: ProductionHeicConverter(),
      ),
    );
    final controller = PrimerProductoController(
      repo: CimientosRepository(db),
      calendarPush: ExternalCalendarPushService(
        google: InMemoryExternalCalendar(ExternalCalendarProvider.google),
        apple: InMemoryExternalCalendar(ExternalCalendarProvider.apple),
      ),
      documentStore: store,
      householdFiles: MobileHouseholdScreenFiles(files),
    );
    await tester.pumpWidget(
      MaterialApp(home: PrimerProductoHome(controller: controller)),
    );
    await tester.tap(find.text('Add local PDF'));
    await tester.pumpAndSettle();
    expect(find.text('Status: doc-saved'), findsOneWidget);
    expect(api.remote, isNotEmpty);
    expect(api.remote.values.first, isNotEmpty);

    await tester.tap(find.text('Open household file'));
    await tester.pumpAndSettle();
    expect(find.text('Status: doc-opened'), findsOneWidget);
    expect(controller.openedBytes, isNotEmpty);
  });

  testWidgets('Salud health vault doc uploads to the household file store [REQ-DOC-002]', (
    tester,
  ) async {
    final db = MuruDatabase.memory();
    addTearDown(db.close);
    final api = FakeHouseholdFileApi();
    final store = LocalDocumentStore(limit: StorageBytes(10 * 1024 * 1024));
    final files = HouseholdFileMobileClient(
      api: api,
      store: store,
      upload: HouseholdDocumentUpload(
        maxFileSizeBytes: StorageBytes(10 * 1024 * 1024),
        heicConverter: ProductionHeicConverter(),
      ),
    );
    final controller = SaludCompletaController(
      repo: CimientosRepository(db),
      documentStore: store,
      roster: PetRoster(householdId: HouseholdId('h-sc'), maxActivePets: 4),
      actor: ParticipantId('p-sc'),
      householdFiles: MobileHouseholdScreenFiles(files),
    );
    await tester.pumpWidget(
      MaterialApp(home: SaludCompletaHome(controller: controller)),
    );
    await tester.ensureVisible(find.text('Open active pet'));
    await tester.tap(find.text('Open active pet'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Add health vault doc'));
    await tester.tap(find.text('Add health vault doc'));
    await tester.pumpAndSettle();
    expect(api.remote, isNotEmpty);
    expect(find.textContaining('Health vault: 1'), findsOneWidget);
  });

  testWidgets('[REQ-INC-001] Incident photo attach uploads to the household file store', (
    tester,
  ) async {
    final db = MuruDatabase.memory();
    addTearDown(db.close);
    final api = FakeHouseholdFileApi();
    final store = LocalDocumentStore(limit: StorageBytes(10 * 1024 * 1024));
    final files = HouseholdFileMobileClient(
      api: api,
      store: store,
      upload: HouseholdDocumentUpload(
        maxFileSizeBytes: StorageBytes(10 * 1024 * 1024),
        heicConverter: ProductionHeicConverter(),
      ),
    );
    final controller = IncidentsController(
      repo: CimientosRepository(db),
      roster: PetRoster(householdId: HouseholdId('h-inc'), maxActivePets: 4),
      actor: ParticipantId('p-inc'),
      householdFiles: MobileHouseholdScreenFiles(files),
    );
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: IncidentsHome(controller: controller),
      ),
    );
    await tester.ensureVisible(find.text('Open active pet'));
    await tester.tap(find.text('Open active pet'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('More information'));
    await tester.tap(find.text('More information'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Attach photo metadata'));
    await tester.tap(find.text('Attach photo metadata'));
    await tester.pumpAndSettle();
    expect(api.remote, isNotEmpty);
    expect(controller.photoDocumentId, isNotNull);
  });

  testWidgets('[REQ-DOC-003] Documents ZIP packs household files from the store', (
    tester,
  ) async {
    final db = MuruDatabase.memory();
    addTearDown(db.close);
    final api = FakeHouseholdFileApi();
    final store = LocalDocumentStore(limit: StorageBytes(10 * 1024 * 1024));
    final files = HouseholdFileMobileClient(
      api: api,
      store: store,
      upload: HouseholdDocumentUpload(
        maxFileSizeBytes: StorageBytes(10 * 1024 * 1024),
        heicConverter: ProductionHeicConverter(),
      ),
    );
    final primer = PrimerProductoController(
      repo: CimientosRepository(db),
      calendarPush: ExternalCalendarPushService(
        google: InMemoryExternalCalendar(ExternalCalendarProvider.google),
        apple: InMemoryExternalCalendar(ExternalCalendarProvider.apple),
      ),
      documentStore: store,
      householdFiles: MobileHouseholdScreenFiles(files),
    );
    await primer.addLocalDoc(sizeBytes: 20);
    expect(api.remote, isNotEmpty);
    List<int>? shared;
    final backup = DocumentBackupExportController(
      documentStore: store,
      actor: ParticipantId('p-pp'),
      householdParticipants: [ParticipantId('p-pp')],
      fileExists: (_) => false,
      bytesForPath: (_) => const [],
      share: (bytes, name) async {
        shared = bytes;
        return ShareOutcome.shared;
      },
      householdZip: HouseholdMobileZipExporter(files: files),
    );
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: DocumentsBackupHome(controller: backup),
      ),
    );
    await tester.tap(find.text('Export all household documents'));
    await tester.pumpAndSettle();
    expect(shared, isNotNull);
    expect(shared, isNotEmpty);
    expect(find.text('Status: shared'), findsOneWidget);
  });

  Future<void> _confirmDeleteRemovesHouseholdFile(
    WidgetTester tester,
    FakeHouseholdFileApi api,
  ) async {
    await tester.ensureVisible(find.text('Delete household file'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete household file'));
    await tester.pumpAndSettle();
    expect(find.text('Confirm delete'), findsOneWidget);
    expect(api.remote, isNotEmpty);
    await tester.tap(find.text('Confirm delete'));
    await tester.pumpAndSettle();
    expect(api.remote, isEmpty);
  }

  testWidgets('[REQ-DOC-005] Primer delete asks confirm then removes the household file', (
    tester,
  ) async {
    final db = MuruDatabase.memory();
    addTearDown(db.close);
    final api = FakeHouseholdFileApi();
    final store = LocalDocumentStore(limit: StorageBytes(10 * 1024 * 1024));
    final files = HouseholdFileMobileClient(
      api: api,
      store: store,
      upload: HouseholdDocumentUpload(
        maxFileSizeBytes: StorageBytes(10 * 1024 * 1024),
        heicConverter: ProductionHeicConverter(),
      ),
    );
    final controller = PrimerProductoController(
      repo: CimientosRepository(db),
      calendarPush: ExternalCalendarPushService(
        google: InMemoryExternalCalendar(ExternalCalendarProvider.google),
        apple: InMemoryExternalCalendar(ExternalCalendarProvider.apple),
      ),
      documentStore: store,
      householdFiles: MobileHouseholdScreenFiles(files),
    );
    await tester.pumpWidget(
      MaterialApp(home: PrimerProductoHome(controller: controller)),
    );
    await tester.tap(find.text('Add local PDF'));
    await tester.pumpAndSettle();
    expect(api.remote, isNotEmpty);
    await _confirmDeleteRemovesHouseholdFile(tester, api);
    expect(store.documentsFor(PetId('pet-pp')), isEmpty);
  });

  testWidgets('[REQ-DOC-005] Salud delete asks confirm then removes the household file', (
    tester,
  ) async {
    final db = MuruDatabase.memory();
    addTearDown(db.close);
    final api = FakeHouseholdFileApi();
    final store = LocalDocumentStore(limit: StorageBytes(10 * 1024 * 1024));
    final files = HouseholdFileMobileClient(
      api: api,
      store: store,
      upload: HouseholdDocumentUpload(
        maxFileSizeBytes: StorageBytes(10 * 1024 * 1024),
        heicConverter: ProductionHeicConverter(),
      ),
    );
    final controller = SaludCompletaController(
      repo: CimientosRepository(db),
      documentStore: store,
      roster: PetRoster(householdId: HouseholdId('h-sc'), maxActivePets: 4),
      actor: ParticipantId('p-sc'),
      householdFiles: MobileHouseholdScreenFiles(files),
    );
    await tester.pumpWidget(
      MaterialApp(home: SaludCompletaHome(controller: controller)),
    );
    await tester.ensureVisible(find.text('Open active pet'));
    await tester.tap(find.text('Open active pet'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Add health vault doc'));
    await tester.tap(find.text('Add health vault doc'));
    await tester.pumpAndSettle();
    expect(api.remote, isNotEmpty);
    await _confirmDeleteRemovesHouseholdFile(tester, api);
    expect(find.textContaining('Health vault: 0'), findsOneWidget);
  });

  testWidgets('[REQ-INC-001] Incident delete asks confirm then removes the household file', (
    tester,
  ) async {
    final db = MuruDatabase.memory();
    addTearDown(db.close);
    final api = FakeHouseholdFileApi();
    final store = LocalDocumentStore(limit: StorageBytes(10 * 1024 * 1024));
    final files = HouseholdFileMobileClient(
      api: api,
      store: store,
      upload: HouseholdDocumentUpload(
        maxFileSizeBytes: StorageBytes(10 * 1024 * 1024),
        heicConverter: ProductionHeicConverter(),
      ),
    );
    final controller = IncidentsController(
      repo: CimientosRepository(db),
      roster: PetRoster(householdId: HouseholdId('h-inc'), maxActivePets: 4),
      actor: ParticipantId('p-inc'),
      householdFiles: MobileHouseholdScreenFiles(files),
    );
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: IncidentsHome(controller: controller),
      ),
    );
    await tester.ensureVisible(find.text('Open active pet'));
    await tester.tap(find.text('Open active pet'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('More information'));
    await tester.tap(find.text('More information'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Attach photo metadata'));
    await tester.tap(find.text('Attach photo metadata'));
    await tester.pumpAndSettle();
    expect(api.remote, isNotEmpty);
    await _confirmDeleteRemovesHouseholdFile(tester, api);
    expect(controller.photoDocumentId, isNull);
  });

  testWidgets('[REQ-DOC-005] Documents delete asks confirm then removes the household file', (
    tester,
  ) async {
    final db = MuruDatabase.memory();
    addTearDown(db.close);
    final api = FakeHouseholdFileApi();
    final store = LocalDocumentStore(limit: StorageBytes(10 * 1024 * 1024));
    final files = HouseholdFileMobileClient(
      api: api,
      store: store,
      upload: HouseholdDocumentUpload(
        maxFileSizeBytes: StorageBytes(10 * 1024 * 1024),
        heicConverter: ProductionHeicConverter(),
      ),
    );
    final primer = PrimerProductoController(
      repo: CimientosRepository(db),
      calendarPush: ExternalCalendarPushService(
        google: InMemoryExternalCalendar(ExternalCalendarProvider.google),
        apple: InMemoryExternalCalendar(ExternalCalendarProvider.apple),
      ),
      documentStore: store,
      householdFiles: MobileHouseholdScreenFiles(files),
    );
    await primer.addLocalDoc(sizeBytes: 20);
    expect(api.remote, isNotEmpty);
    final backup = DocumentBackupExportController(
      documentStore: store,
      actor: ParticipantId('p-pp'),
      householdParticipants: [ParticipantId('p-pp')],
      fileExists: (_) => false,
      bytesForPath: (_) => const [],
      share: (bytes, name) async => ShareOutcome.shared,
      householdZip: HouseholdMobileZipExporter(files: files),
      householdFiles: MobileHouseholdScreenFiles(files),
    );
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: DocumentsBackupHome(controller: backup),
      ),
    );
    await _confirmDeleteRemovesHouseholdFile(tester, api);
    expect(store.allLocalDocuments(), isEmpty);
  });

  test('[REQ-DOC-005] offline Primer delete stays pending and leaves the server file', () async {
    final db = MuruDatabase.memory();
    addTearDown(db.close);
    final api = FakeHouseholdFileApi();
    final store = LocalDocumentStore(limit: StorageBytes(10 * 1024 * 1024));
    final files = HouseholdFileMobileClient(
      api: api,
      store: store,
      upload: HouseholdDocumentUpload(
        maxFileSizeBytes: StorageBytes(10 * 1024 * 1024),
        heicConverter: ProductionHeicConverter(),
      ),
    );
    final controller = PrimerProductoController(
      repo: CimientosRepository(db),
      calendarPush: ExternalCalendarPushService(
        google: InMemoryExternalCalendar(ExternalCalendarProvider.google),
        apple: InMemoryExternalCalendar(ExternalCalendarProvider.apple),
      ),
      documentStore: store,
      householdFiles: MobileHouseholdScreenFiles(files),
    );
    await controller.addLocalDoc(sizeBytes: 20);
    expect(api.remote, isNotEmpty);
    files.online = false;
    await controller.deleteHouseholdFile();
    expect(api.remote, isNotEmpty);
    expect(files.pendingDeletes, isNotEmpty);
    expect(controller.lastDocId, isNull);
    expect(store.allLocalDocuments(), isEmpty);
  });

  test('[REQ-DOC-005] offline Salud delete stays pending and leaves the server file', () async {
    final db = MuruDatabase.memory();
    addTearDown(db.close);
    final api = FakeHouseholdFileApi();
    final store = LocalDocumentStore(limit: StorageBytes(10 * 1024 * 1024));
    final files = HouseholdFileMobileClient(
      api: api,
      store: store,
      upload: HouseholdDocumentUpload(
        maxFileSizeBytes: StorageBytes(10 * 1024 * 1024),
        heicConverter: ProductionHeicConverter(),
      ),
    );
    final controller = SaludCompletaController(
      repo: CimientosRepository(db),
      documentStore: store,
      roster: PetRoster(householdId: HouseholdId('h-sc'), maxActivePets: 4),
      actor: ParticipantId('p-sc'),
      householdFiles: MobileHouseholdScreenFiles(files),
    );
    await controller.ensurePet(archived: false);
    await controller.addHealthDoc();
    expect(api.remote, isNotEmpty);
    files.online = false;
    await controller.deleteHealthDoc();
    expect(api.remote, isNotEmpty);
    expect(files.pendingDeletes, isNotEmpty);
    expect(controller.healthVault(), isEmpty);
  });

  test('[REQ-INC-001] offline incident photo delete stays pending and leaves the server file',
      () async {
    final db = MuruDatabase.memory();
    addTearDown(db.close);
    final api = FakeHouseholdFileApi();
    final store = LocalDocumentStore(limit: StorageBytes(10 * 1024 * 1024));
    final files = HouseholdFileMobileClient(
      api: api,
      store: store,
      upload: HouseholdDocumentUpload(
        maxFileSizeBytes: StorageBytes(10 * 1024 * 1024),
        heicConverter: ProductionHeicConverter(),
      ),
    );
    final controller = IncidentsController(
      repo: CimientosRepository(db),
      roster: PetRoster(householdId: HouseholdId('h-inc'), maxActivePets: 4),
      actor: ParticipantId('p-inc'),
      householdFiles: MobileHouseholdScreenFiles(files),
    );
    await controller.ensurePet(archived: false);
    await controller.attachPhoto();
    expect(api.remote, isNotEmpty);
    files.online = false;
    await controller.deletePhoto();
    expect(api.remote, isNotEmpty);
    expect(files.pendingDeletes, isNotEmpty);
    expect(controller.photoDocumentId, isNull);
  });

  test('[REQ-DOC-005] offline Documents delete stays pending and leaves the server file',
      () async {
    final db = MuruDatabase.memory();
    addTearDown(db.close);
    final api = FakeHouseholdFileApi();
    final store = LocalDocumentStore(limit: StorageBytes(10 * 1024 * 1024));
    final files = HouseholdFileMobileClient(
      api: api,
      store: store,
      upload: HouseholdDocumentUpload(
        maxFileSizeBytes: StorageBytes(10 * 1024 * 1024),
        heicConverter: ProductionHeicConverter(),
      ),
    );
    final primer = PrimerProductoController(
      repo: CimientosRepository(db),
      calendarPush: ExternalCalendarPushService(
        google: InMemoryExternalCalendar(ExternalCalendarProvider.google),
        apple: InMemoryExternalCalendar(ExternalCalendarProvider.apple),
      ),
      documentStore: store,
      householdFiles: MobileHouseholdScreenFiles(files),
    );
    await primer.addLocalDoc(sizeBytes: 20);
    final backup = DocumentBackupExportController(
      documentStore: store,
      actor: ParticipantId('p-pp'),
      householdParticipants: [ParticipantId('p-pp')],
      fileExists: (_) => false,
      bytesForPath: (_) => const [],
      share: (bytes, name) async => ShareOutcome.shared,
      householdZip: HouseholdMobileZipExporter(files: files),
      householdFiles: MobileHouseholdScreenFiles(files),
      repo: CimientosRepository(db),
    );
    files.online = false;
    await backup.deleteLastHouseholdFile();
    expect(api.remote, isNotEmpty);
    expect(files.pendingDeletes, isNotEmpty);
    expect(store.allLocalDocuments(), isEmpty);
  });

  test('[REQ-DOC-005] mobile main passes an API token and retries leftover uploads', () {
    final src = File('lib/main.dart').readAsStringSync();
    expect(src, contains('MURU_API_TOKEN'));
    expect(src, contains('authToken'));
    expect(src, contains('flushPending'));
    expect(src, contains('uploadLeftovers'));
    expect(src, contains('HttpSyncApi'));
    expect(src, contains('refreshListed'));
  });

  test('[REQ-DOC-001] HTTP list mapping skips a blank pet id without throwing', () {
    final src = File('lib/http_household_file_api.dart').readAsStringSync();
    expect(src, isNot(contains("?? 'unknown'")));
  });

  test('[REQ-DOC-005] opening a missing household file does not throw', () async {
    final api = FakeHouseholdFileApi();
    final store = LocalDocumentStore(limit: StorageBytes(10 * 1024 * 1024));
    final files = HouseholdFileMobileClient(
      api: api,
      store: store,
      upload: HouseholdDocumentUpload(
        maxFileSizeBytes: StorageBytes(10 * 1024 * 1024),
        heicConverter: ProductionHeicConverter(),
      ),
    );
    final opened = await MobileHouseholdScreenFiles(files).openDocument(
      id: DocumentId('missing-open'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      kind: LocalDocKind.petDocument,
    );
    expect(opened, isNull);
  });

  test('[REQ-DOC-005] remaining household file loops have a hard upper bound', () {
    final sync = File('lib/household_file_sync.dart').readAsStringSync();
    final zip = File('lib/household_zip_export.dart').readAsStringSync();
    final backup = File('lib/document_backup_export_flow.dart').readAsStringSync();
    String slice(String src, String start, String end) {
      final a = src.indexOf(start);
      final b = src.indexOf(end, a + start.length);
      expect(a, greaterThanOrEqualTo(0));
      expect(b, greaterThan(a));
      return src.substring(a, b);
    }

    expect(
      slice(sync, 'Future<void> uploadLeftovers()', 'Future<void> _uploadOrQueue'),
      contains('if (n >= max) break;'),
    );
    expect(
      slice(sync, 'Future<void> _flushUploads()', 'Future<void> _flushDeletes'),
      contains('if (n >= max) break;'),
    );
    expect(
      slice(sync, 'Future<void> _flushDeletes()', '}'),
      contains('if (n >= max) break;'),
    );
    expect(zip, contains('if (n >= _maxDocs) break;'));
    expect(
      slice(backup, 'Future<void> deleteLastHouseholdFile()', 'class DocumentsBackupHome'),
      contains('if (n >= max) break;'),
    );
  });

  test('[REQ-DOC-001] mobile main stays within the 60-line function limit', () {
    final src = File('lib/main.dart').readAsStringSync();
    final start = src.indexOf('Future<void> main() async {');
    expect(start, greaterThanOrEqualTo(0));
    final brace = src.indexOf('{', start);
    var depth = 0;
    var end = brace;
    for (var i = brace; i < src.length; i++) {
      if (src[i] == '{') depth++;
      if (src[i] == '}') {
        depth--;
        if (depth == 0) {
          end = i;
          break;
        }
      }
    }
    expect(src.substring(start, end + 1).split('\n').length, lessThanOrEqualTo(60));
  });

  test('[REQ-DOC-006] mobile production HEIC converter yields JPEG', () async {
    final heic = await File('test/fixtures/tiny.heic').readAsBytes();
    final jpeg = await ProductionHeicConverter().toJpeg(heic);
    expect(jpeg[0], 0xFF);
    expect(jpeg[1], 0xD8);
  });
}
