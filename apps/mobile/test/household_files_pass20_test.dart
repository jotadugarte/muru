import 'package:flutter_test/flutter_test.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_mobile/household_file_sync.dart';

class _HeicJpegApi extends FakeHouseholdFileApi {
  var failFirstUpload = true;
  var failExists = false;

  @override
  Future<void> upload({
    required DocumentId id,
    required List<int> bytes,
    required MimeType mimeType,
    PetId? petId,
    LocalDocKind kind = LocalDocKind.petDocument,
    bool retry = false,
  }) async {
    if (failFirstUpload) {
      failFirstUpload = false;
      throw StateError('upload_failed');
    }
    final stored = mimeType == MimeType.heic
        ? const [0xFF, 0xD8, 0xFF, 0xD9]
        : bytes;
    await super.upload(
      id: id,
      bytes: stored,
      mimeType: mimeType == MimeType.heic ? MimeType.jpeg : mimeType,
      petId: petId,
      kind: kind,
      retry: retry,
    );
  }

  @override
  Future<bool> exists(DocumentId id) async {
    if (failExists) throw StateError('exists_failed');
    return super.exists(id);
  }
}

class _HeicRejectApi extends FakeHouseholdFileApi {
  @override
  Future<void> upload({
    required DocumentId id,
    required List<int> bytes,
    required MimeType mimeType,
    PetId? petId,
    LocalDocKind kind = LocalDocKind.petDocument,
    bool retry = false,
  }) async {
    throw HouseholdFileRejectedException('heic_conversion_failed');
  }
}

void main() {
  test('[REQ-DOC-006] HEIC fallback retry replaces cached HEIC with the stored JPG', () async {
    final api = _HeicJpegApi()..failExists = true;
    final client = HouseholdFileMobileClient(
      api: api,
      store: LocalDocumentStore(limit: StorageBytes(10 * 1024 * 1024)),
      upload: HouseholdDocumentUpload(
        maxFileSizeBytes: StorageBytes(10 * 1024 * 1024),
        heicConverter: FailingHeicConverter(),
      ),
    );
    const heic = [0, 0, 0, 24, 102, 116, 121, 112];
    await client.add(
      id: DocumentId('heic-flush'),
      petId: PetId('luna'),
      mimeType: MimeType.heic,
      bytes: heic,
      kind: LocalDocKind.petDocument,
    );
    expect(client.pendingUploads, contains('heic-flush'));
    api.failExists = false;
    await client.flushPending();
    expect(api.remote['heic-flush'], const [0xFF, 0xD8, 0xFF, 0xD9]);
    expect(client.localBytes(DocumentId('heic-flush')), const [0xFF, 0xD8, 0xFF, 0xD9]);
  });

  test('[REQ-DOC-006] rejected HEIC fallback does not keep a local half file', () async {
    final store = LocalDocumentStore(limit: StorageBytes(10 * 1024 * 1024));
    final client = HouseholdFileMobileClient(
      api: _HeicRejectApi(),
      store: store,
      upload: HouseholdDocumentUpload(
        maxFileSizeBytes: StorageBytes(10 * 1024 * 1024),
        heicConverter: FailingHeicConverter(),
      ),
    );
    await client.add(
      id: DocumentId('heic-reject'),
      petId: PetId('luna'),
      mimeType: MimeType.heic,
      bytes: const [0, 0, 0, 24, 102, 116, 121, 112],
      kind: LocalDocKind.petDocument,
    );
    expect(client.warning, 'Could not convert HEIC to JPG');
    expect(
      store.allLocalDocuments().map((doc) => doc.id.value),
      isNot(contains('heic-reject')),
    );
    expect(client.localBytes(DocumentId('heic-reject')), isNull);
  });
}
