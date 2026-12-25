import 'package:flutter_test/flutter_test.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_mobile/household_file_sync.dart';
import 'package:muru_mobile/production_heic_converter_stub.dart';
import 'package:muru_household_web/household_web_files.dart';

class _RetrySpyApi extends FakeHouseholdFileApi {
  final retries = <bool>[];

  @override
  Future<void> upload({
    required DocumentId id,
    required List<int> bytes,
    required MimeType mimeType,
    PetId? petId,
    LocalDocKind kind = LocalDocKind.petDocument,
    bool retry = false,
  }) async {
    retries.add(retry);
    if (retries.length == 1) {
      throw StateError('upload_failed');
    }
    await super.upload(
      id: id,
      bytes: bytes,
      mimeType: mimeType,
      petId: petId,
      kind: kind,
      retry: retry,
    );
  }
}

void main() {
  test('[REQ-DOC-006] web HEIC retry sends retry true so a delete is not restored', () async {
    final api = _RetrySpyApi();
    final client = HouseholdWebFileClient(
      api: api,
      upload: HouseholdDocumentUpload(
        maxFileSizeBytes: StorageBytes(10 * 1024 * 1024),
        heicConverter: ProductionHeicConverter(),
      ),
    );
    await client.add(
      id: DocumentId('heic-retry'),
      petId: PetId('luna'),
      mimeType: MimeType.heic,
      bytes: const [1, 2, 3, 4],
    );
    expect(client.canRetry, isTrue);
    await api.delete(DocumentId('heic-retry'));
    await client.retry();
    expect(api.retries, contains(true));
    expect(api.remote.containsKey('heic-retry'), isFalse);
  });

  test('[REQ-DOC-005] web list refresh retries a failed add of the same DocumentId', () async {
    final api = FakeHouseholdFileApi()..failNextUpload = true;
    final client = HouseholdWebFileClient(
      api: api,
      upload: HouseholdDocumentUpload(
        maxFileSizeBytes: StorageBytes(10 * 1024 * 1024),
        heicConverter: FakeHeicConverter(jpegBytes: const [1, 2, 3]),
      ),
    );
    await client.add(
      id: DocumentId('web-retry'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: const [1, 2, 3, 4],
    );
    expect(api.remote.containsKey('web-retry'), isFalse);
    await client.refreshListed();
    expect(api.remote['web-retry'], const [1, 2, 3, 4]);
  });

  test('[REQ-DOC-005] web replace keeps the old file when the new upload fails', () async {
    final api = FakeHouseholdFileApi();
    final client = HouseholdWebFileClient(
      api: api,
      upload: HouseholdDocumentUpload(
        maxFileSizeBytes: StorageBytes(10 * 1024 * 1024),
        heicConverter: FakeHeicConverter(jpegBytes: const [1, 2, 3]),
      ),
    );
    await client.add(
      id: DocumentId('old-pdf'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: const [1, 2, 3, 4],
    );
    api.failNextUpload = true;
    await client.replace(
      oldId: DocumentId('old-pdf'),
      id: DocumentId('new-pdf'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: const [5, 6, 7, 8],
    );
    expect(api.remote.containsKey('old-pdf'), isTrue);
  });
}
