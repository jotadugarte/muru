import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_household_web/app_bootstrap.dart';
import 'package:muru_household_web/household_web_documents_home.dart';
import 'package:muru_household_web/household_web_files.dart';
import 'package:muru_household_web/household_web_zip.dart';
import 'package:muru_mobile/household_file_sync.dart';

class _FailOneDownloadApi extends FakeHouseholdFileApi {
  String? failId;

  @override
  Future<List<int>> download(DocumentId id) async {
    if (id.value == failId) throw StateError('missing');
    return super.download(id);
  }
}

void main() {
  testWidgets('[REQ-DOC-003] web ZIP keeps a missing-file warning on a partial export', (
    tester,
  ) async {
    final api = _FailOneDownloadApi();
    final files = HouseholdWebFileClient(
      api: api,
      upload: HouseholdDocumentUpload(
        maxFileSizeBytes: StorageBytes(10 * 1024 * 1024),
        heicConverter: FakeHeicConverter(jpegBytes: const [1, 2, 3]),
      ),
    );
    await files.add(
      id: DocumentId('ok-zip'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: const [0x25, 0x50, 0x44, 0x46],
    );
    await files.add(
      id: DocumentId('miss-zip'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: const [0x25, 0x50, 0x44, 0x46, 1],
    );
    api.failId = 'miss-zip';
    final zip = HouseholdWebZipExporter(files: files, api: api);
    await tester.pumpWidget(
      MaterialApp(
        home: HouseholdWebDocumentsHome(
          zip: zip,
          files: files,
          download: (bytes, name) async {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Export household ZIP'));
    await tester.pumpAndSettle();
    expect(find.textContaining('could not be downloaded'), findsOneWidget);
    expect(find.textContaining('shared'), findsNothing);
  });

  test('[REQ-DOC-003] web ZIP total download miss is not reported as empty', () async {
    final api = _FailOneDownloadApi();
    final files = HouseholdWebFileClient(
      api: api,
      upload: HouseholdDocumentUpload(
        maxFileSizeBytes: StorageBytes(10 * 1024 * 1024),
        heicConverter: FakeHeicConverter(jpegBytes: const [1, 2, 3]),
      ),
    );
    await files.add(
      id: DocumentId('only-miss'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: const [0x25, 0x50, 0x44, 0x46],
    );
    api.failId = 'only-miss';
    final zip = HouseholdWebZipExporter(files: files, api: api);
    expect(await zip.exportHousehold(), isNull);
    expect(zip.error, isNot(contains('No documents')));
    expect(zip.error, contains('could not be downloaded'));
  });

  testWidgets('[REQ-DOC-005] web Documents delete stays view-only on an archived pet', (
    tester,
  ) async {
    final api = FakeHouseholdFileApi();
    final boot = HouseholdWebBootstrap(fileApi: api);
    addTearDown(boot.db.close);
    await boot.primer.saveFullProfile(name: 'Luna', species: 'cat');
    await boot.primer.addLocalDoc(sizeBytes: 20);
    await boot.repo.setPetArchived(PetId('pet-pp'), archived: true);
    await tester.pumpWidget(
      MaterialApp(
        home: HouseholdWebDocumentsHome(
          zip: boot.zip,
          files: boot.webFiles,
          petArchived: (petId) async =>
              (await boot.repo.getPetProfile(petId))?.archived ?? false,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete household file'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirm delete'));
    await tester.pumpAndSettle();
    expect(api.remote, isNotEmpty);
    expect(find.textContaining('view-only'), findsOneWidget);
  });

  testWidgets('[REQ-SAL-005] web Documents delete marks a lab attachment missing', (
    tester,
  ) async {
    final api = FakeHouseholdFileApi();
    final boot = HouseholdWebBootstrap(fileApi: api);
    addTearDown(boot.db.close);
    await boot.salud.ensurePet(archived: false);
    await boot.salud.addHealthDoc();
    await boot.salud.addLab();
    final lab = boot.salud.labs.forPet(PetId('pet-sc')).single;
    expect(lab.attachmentId, isNotNull);
    final id = lab.attachmentId!;
    await tester.pumpWidget(
      MaterialApp(
        home: HouseholdWebDocumentsHome(
          zip: boot.zip,
          files: boot.webFiles,
          afterDelete: (docId) async {
            await boot.repo.deleteLocalDocumentMeta(docId);
            boot.salud.labs.markAttachmentMissing(docId);
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete ${id.value}'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirm delete'));
    await tester.pumpAndSettle();
    final after = boot.salud.labs.forPet(PetId('pet-sc')).single;
    expect(after.attachmentMissing, isTrue);
  });

  test('[REQ-SAL-005] web shell wires Documents archived lookup and lab missing mark', () {
    final src = File('lib/household_shell.dart').readAsStringSync();
    expect(src, contains('petArchived'));
    expect(src, contains('afterDelete'));
  });
}
