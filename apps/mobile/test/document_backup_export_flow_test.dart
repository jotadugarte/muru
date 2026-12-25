import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_mobile/document_backup_export_flow.dart';
import 'package:muru_mobile/household_file_sync.dart';
import 'package:muru_mobile/household_zip_export.dart';
import 'package:muru_mobile/l10n/app_localizations.dart';

/// REQ-DOC-003 / REQ-DOC-004 — Documents + Settings backup/export UI
void main() {
  late LocalDocumentStore store;
  late List<ShareOutcome> outcomes;
  late DocumentBackupExportController controller;

  setUp(() {
    store = LocalDocumentStore(limit: StorageBytes(10000));
    outcomes = <ShareOutcome>[];
    controller = DocumentBackupExportController(
      documentStore: store,
      actor: ParticipantId('member-1'),
      householdParticipants: [
        ParticipantId('owner-1'),
        ParticipantId('member-1'),
      ],
      petIds: [PetId('luna'), PetId('max')],
      fileExists: (p) => p.value.startsWith('/ok'),
      bytesForPath: (_) => utf8Bytes('x'),
      share: (bytes, name) async {
        expect(bytes, isNotEmpty);
        expect(name, 'muru-documents.zip');
        final o = outcomes.isEmpty ? ShareOutcome.shared : outcomes.removeAt(0);
        return o;
      },
    );
  });

  Future<void> pumpDocs(WidgetTester tester, {Locale locale = const Locale('en')}) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: DocumentsBackupHome(controller: controller),
      ),
    );
  }

  testWidgets('guidance + household export share [REQ-DOC-003][REQ-DOC-004]',
      (tester) async {
    store.add(
      LocalDocument(
        id: DocumentId('d1'),
        petId: PetId('luna'),
        mimeType: MimeType.pdf,
        path: FilePath('/ok/a.pdf'),
        size: StorageBytes(1),
        kind: LocalDocKind.petDocument,
      ),
    );
    await pumpDocs(tester);
    expect(
      find.textContaining('every device'),
      findsOneWidget,
    );
    await tester.tap(find.text('Export all household documents'));
    await tester.pumpAndSettle();
    expect(find.text('Status: shared'), findsOneWidget);
  });

  testWidgets('[REQ-DOC-003] empty export shows message BE-10=A', (tester) async {
    await pumpDocs(tester);
    await tester.tap(find.text('Export all household documents'));
    await tester.pumpAndSettle();
    expect(find.text('No documents to export'), findsOneWidget);
    expect(find.text('Status: empty'), findsOneWidget);
  });

  testWidgets('[REQ-DOC-003] share cancel is neutral BE-10=A', (tester) async {
    store.add(
      LocalDocument(
        id: DocumentId('d1'),
        petId: PetId('luna'),
        mimeType: MimeType.pdf,
        path: FilePath('/ok/a.pdf'),
        size: StorageBytes(1),
        kind: LocalDocKind.petDocument,
      ),
    );
    outcomes.add(ShareOutcome.cancelled);
    await pumpDocs(tester);
    await tester.tap(find.text('Export all household documents'));
    await tester.pumpAndSettle();
    expect(find.text('Status: cancelled'), findsOneWidget);
    expect(find.textContaining('Could not export'), findsNothing);
  });

  testWidgets('[REQ-DOC-003] per-pet export button present BE-7=AB', (tester) async {
    await pumpDocs(tester);
    expect(find.textContaining('Export this pet: luna'), findsOneWidget);
    expect(find.textContaining('Export this pet: max'), findsOneWidget);
  });

  testWidgets('[REQ-DOC-005] Settings shortcut opens Documents BE-12=C BE-FC-1=A',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: SettingsHome(controller: controller),
      ),
    );
    expect(find.textContaining('Settings'), findsWidgets);
    expect(find.textContaining('Backup'), findsWidgets);
    await tester.tap(find.text('Documents & backup'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Documents'), findsWidgets);
    expect(find.textContaining('every device'), findsOneWidget);
  });

  testWidgets('Spanish guidance string [REQ-DOC-004]', (tester) async {
    await pumpDocs(tester, locale: const Locale('es'));
    expect(find.textContaining('cada dispositivo'), findsOneWidget);
  });

  testWidgets('[REQ-DOC-003] share failed shows error + retry BM-069', (tester) async {
    store.add(
      LocalDocument(
        id: DocumentId('d1'),
        petId: PetId('luna'),
        mimeType: MimeType.pdf,
        path: FilePath('/ok/a.pdf'),
        size: StorageBytes(1),
        kind: LocalDocKind.petDocument,
      ),
    );
    outcomes.add(ShareOutcome.failed);
    outcomes.add(ShareOutcome.shared);
    await pumpDocs(tester);
    await tester.tap(find.text('Export all household documents'));
    await tester.pumpAndSettle();
    expect(find.text('Could not export documents'), findsOneWidget);
    expect(find.text('Status: error'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Status: shared'), findsOneWidget);
  });

  testWidgets('[REQ-DOC-003] non-household actor cannot export BE-11=A', (tester) async {
    final outsider = DocumentBackupExportController(
      documentStore: store,
      actor: ParticipantId('stranger'),
      householdParticipants: [ParticipantId('member-1')],
      fileExists: (_) => true,
      bytesForPath: (_) => utf8Bytes('x'),
      share: (bytes, name) async => ShareOutcome.shared,
    );
    store.add(
      LocalDocument(
        id: DocumentId('d1'),
        petId: PetId('luna'),
        mimeType: MimeType.pdf,
        path: FilePath('/ok/a.pdf'),
        size: StorageBytes(1),
        kind: LocalDocKind.petDocument,
      ),
    );
    await outsider.exportHousehold();
    expect(outsider.status, 'forbidden');
    expect(outsider.canExport, isFalse);
  });

  test('[REQ-DOC-003] per-pet export uses household ZIP when local bytes are absent',
      () async {
    final api = FakeHouseholdFileApi();
    await api.upload(
      id: DocumentId('pet-zip'),
      bytes: const [0x25, 0x50, 0x44, 0x46],
      mimeType: MimeType.pdf,
      petId: PetId('luna'),
    );
    final files = HouseholdFileMobileClient(
      api: api,
      store: store,
      upload: HouseholdDocumentUpload(
        maxFileSizeBytes: StorageBytes(10 * 1024 * 1024),
        heicConverter: FakeHeicConverter(jpegBytes: const [0xFF, 0xD8]),
      ),
    );
    files.online = true;
    Uint8List? shared;
    final backup = DocumentBackupExportController(
      documentStore: store,
      actor: ParticipantId('member-1'),
      householdParticipants: [ParticipantId('member-1')],
      petIds: [PetId('luna')],
      fileExists: (_) => false,
      bytesForPath: (_) => const [],
      share: (bytes, name) async {
        shared = bytes;
        return ShareOutcome.shared;
      },
      householdZip: HouseholdMobileZipExporter(files: files),
    );
    await backup.exportPet(PetId('luna'));
    expect(backup.status, 'shared');
    expect(shared, isNotNull);
  });
}

Uint8List utf8Bytes(String s) => Uint8List.fromList(s.codeUnits);
