import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_household_web/household_web_files.dart';
import 'package:muru_household_web/household_web_zip.dart';
import 'package:muru_mobile/household_file_sync.dart';

void main() {
  test('[REQ-DOC-003] web per-pet ZIP exports only that pet', () async {
    final api = FakeHouseholdFileApi();
    final files = HouseholdWebFileClient(
      api: api,
      upload: HouseholdDocumentUpload(
        maxFileSizeBytes: StorageBytes(10 * 1024 * 1024),
        heicConverter: FakeHeicConverter(jpegBytes: const [1, 2, 3]),
      ),
    );
    await api.upload(
      id: DocumentId('luna-doc'),
      bytes: utf8.encode('%PDF-luna'),
      mimeType: MimeType.pdf,
      petId: PetId('luna'),
    );
    await api.upload(
      id: DocumentId('nube-doc'),
      bytes: utf8.encode('%PDF-nube'),
      mimeType: MimeType.pdf,
      petId: PetId('nube'),
    );
    await files.refreshListed();
    final zip = HouseholdWebZipExporter(files: files, api: api);
    final bytes = await zip.exportPet(PetId('luna'));
    expect(bytes, isNotNull);
    final archive = ZipDecoder().decodeBytes(bytes!);
    final names = [for (final file in archive.files) file.name];
    expect(names.any((name) => name.contains('luna-doc')), isTrue);
    expect(names.any((name) => name.contains('nube-doc')), isFalse);
  });

  test('[REQ-DOC-003] web ZIP keeps a health file kind in the archive name', () async {
    final api = FakeHouseholdFileApi();
    final files = HouseholdWebFileClient(
      api: api,
      upload: HouseholdDocumentUpload(
        maxFileSizeBytes: StorageBytes(10 * 1024 * 1024),
        heicConverter: FakeHeicConverter(jpegBytes: const [1, 2, 3]),
      ),
    );
    await api.upload(
      id: DocumentId('lab-1'),
      bytes: utf8.encode('%PDF-lab'),
      mimeType: MimeType.pdf,
      petId: PetId('luna'),
      kind: LocalDocKind.health,
    );
    await files.refreshListed();
    final zip = HouseholdWebZipExporter(files: files, api: api);
    final bytes = await zip.exportHousehold();
    expect(bytes, isNotNull);
    final archive = ZipDecoder().decodeBytes(bytes!);
    final names = [for (final file in archive.files) file.name];
    expect(names.any((name) => name.contains('health-lab-1')), isTrue);
  });
}
