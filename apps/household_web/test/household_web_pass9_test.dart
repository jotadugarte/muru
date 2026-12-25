import 'package:flutter_test/flutter_test.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_household_web/app_bootstrap.dart';
import 'package:muru_household_web/household_web_files.dart';
import 'package:muru_household_web/household_web_zip.dart';
import 'package:muru_mobile/household_file_sync.dart';

void main() {
  test('[REQ-DOC-003] web ZIP reports a list failure instead of an empty export', () async {
    final api = FakeHouseholdFileApi()..failNextList = true;
    final files = HouseholdWebFileClient(
      api: api,
      upload: HouseholdDocumentUpload(
        maxFileSizeBytes: StorageBytes(10 * 1024 * 1024),
        heicConverter: FakeHeicConverter(jpegBytes: const [1, 2, 3]),
      ),
    );
    final zip = HouseholdWebZipExporter(files: files, api: api);
    expect(await zip.exportHousehold(), isNull);
    expect(zip.error, isNot(contains('No documents')));
    expect(zip.error, isNotNull);
  });

  test('[REQ-DOC-005] web archived pet stays view-only for household files', () async {
    final boot = HouseholdWebBootstrap();
    addTearDown(boot.db.close);
    await boot.salud.ensurePet(archived: true);
    final err = await boot.screenFiles.addDocument(
      id: DocumentId('web-arch'),
      petId: PetId('pet-sc'),
      mimeType: MimeType.pdf,
      bytes: const [0x25, 0x50, 0x44, 0x46],
      kind: LocalDocKind.health,
    );
    expect(err, isNotNull);
    expect(err!.toLowerCase(), contains('view-only'));
  });
}
