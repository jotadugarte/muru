import 'package:flutter_test/flutter_test.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_mobile/household_file_sync.dart';

class _FailDownloadApi extends FakeHouseholdFileApi {
  @override
  Future<List<int>> download(DocumentId id) async {
    throw StateError('download_failed');
  }
}

void main() {
  test('[REQ-DOC-006] offline HEIC fallback keeps the photo in the local store', () async {
    final store = LocalDocumentStore(limit: StorageBytes(10 * 1024 * 1024));
    final client = HouseholdFileMobileClient(
      api: FakeHouseholdFileApi(),
      store: store,
      upload: HouseholdDocumentUpload(
        maxFileSizeBytes: StorageBytes(10 * 1024 * 1024),
        heicConverter: FailingHeicConverter(),
      ),
    );
    client.online = false;
    await client.add(
      id: DocumentId('heic-offline'),
      petId: PetId('luna'),
      mimeType: MimeType.heic,
      bytes: const [1, 2, 3, 4],
      kind: LocalDocKind.petDocument,
    );
    expect(
      store.allLocalDocuments().map((doc) => doc.id.value),
      contains('heic-offline'),
    );
  });

  test('[REQ-DOC-006] stored HEIC fallback with a failed download is not a conversion notice',
      () async {
    final client = HouseholdFileMobileClient(
      api: _FailDownloadApi(),
      store: LocalDocumentStore(limit: StorageBytes(10 * 1024 * 1024)),
      upload: HouseholdDocumentUpload(
        maxFileSizeBytes: StorageBytes(10 * 1024 * 1024),
        heicConverter: FailingHeicConverter(),
      ),
    );
    await client.add(
      id: DocumentId('heic-down'),
      petId: PetId('luna'),
      mimeType: MimeType.heic,
      bytes: const [1, 2, 3, 4],
      kind: LocalDocKind.petDocument,
    );
    expect(client.warning, isNot('Could not convert HEIC to JPG'));
  });
}
