import 'package:flutter_test/flutter_test.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_household_web/household_web_files.dart';
import 'package:muru_household_web/web_household_screen_files.dart';
import 'package:muru_mobile/household_file_sync.dart';

void main() {
  test('[REQ-DOC-005] web Add after a failed delete uploads the new file', () async {
    final api = FakeHouseholdFileApi();
    final client = HouseholdWebFileClient(
      api: api,
      upload: HouseholdDocumentUpload(
        maxFileSizeBytes: StorageBytes(10 * 1024 * 1024),
        heicConverter: FakeHeicConverter(jpegBytes: const [1, 2, 3]),
      ),
    );
    final files = WebHouseholdScreenFiles(client);
    await files.addDocument(
      id: DocumentId('old-id'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: const [0x25, 0x50, 0x44, 0x46],
      kind: LocalDocKind.petDocument,
    );
    api.failNextDelete = true;
    await files.deleteDocument(DocumentId('old-id'));
    expect(client.canRetry, isTrue);
    await files.addDocument(
      id: DocumentId('new-id'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: const [0x25, 0x50, 0x44, 0x46, 1],
      kind: LocalDocKind.petDocument,
    );
    expect(api.remote.containsKey('old-id'), isTrue);
    expect(api.remote.containsKey('new-id'), isTrue);
  });

  test('[REQ-DOC-005] web listed document meta keeps the stored byte length', () async {
    final api = FakeHouseholdFileApi();
    await api.upload(
      id: DocumentId('listed-pdf'),
      bytes: List<int>.filled(20, 1),
      mimeType: MimeType.pdf,
      petId: PetId('luna'),
    );
    final store = LocalDocumentStore(limit: StorageBytes(10 * 1024 * 1024));
    final client = HouseholdWebFileClient(
      api: api,
      upload: HouseholdDocumentUpload(
        maxFileSizeBytes: StorageBytes(10 * 1024 * 1024),
        heicConverter: FakeHeicConverter(jpegBytes: const [1, 2, 3]),
      ),
      documentStore: store,
    );
    await client.refreshListed();
    expect(store.documentsFor(PetId('luna')).single.size.value, 20);
  });
}
