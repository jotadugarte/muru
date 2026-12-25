import 'package:flutter_test/flutter_test.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_mobile/household_file_sync.dart';
import 'package:muru_mobile/household_screen_files.dart';

class _StoreThenFailApi extends FakeHouseholdFileApi {
  @override
  Future<void> upload({
    required DocumentId id,
    required List<int> bytes,
    required MimeType mimeType,
    PetId? petId,
    LocalDocKind kind = LocalDocKind.petDocument,
    bool retry = false,
  }) async {
    await super.upload(
      id: id,
      bytes: bytes,
      mimeType: mimeType,
      petId: petId,
      kind: kind,
      retry: retry,
    );
    throw StateError('upload_failed');
  }
}

void main() {
  test('[REQ-DOC-005] failed session lookup on add returns a notice instead of throwing',
      () async {
    final files = MobileHouseholdScreenFiles(
      HouseholdFileMobileClient(
        api: FakeHouseholdFileApi(),
        store: LocalDocumentStore(limit: StorageBytes(10 * 1024 * 1024)),
        upload: HouseholdDocumentUpload(
          maxFileSizeBytes: StorageBytes(10 * 1024 * 1024),
          heicConverter: FakeHeicConverter(jpegBytes: const [1, 2, 3]),
        ),
      ),
      beforeWrite: () async {
        throw StateError('session lookup failed');
      },
    );
    final notice = await files.addDocument(
      id: DocumentId('lookup-add'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: const [1, 2, 3, 4],
      kind: LocalDocKind.petDocument,
    );
    expect(notice, isNotNull);
    expect(notice, isNot(contains('pending')));
  });

  test('[REQ-DOC-005] pending upload retry does not restore a file another device deleted',
      () async {
    final api = _StoreThenFailApi();
    final client = HouseholdFileMobileClient(
      api: api,
      store: LocalDocumentStore(limit: StorageBytes(10 * 1024 * 1024)),
      upload: HouseholdDocumentUpload(
        maxFileSizeBytes: StorageBytes(10 * 1024 * 1024),
        heicConverter: FakeHeicConverter(jpegBytes: const [1, 2, 3]),
      ),
    );
    await client.add(
      id: DocumentId('late-del'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: const [1, 2, 3, 4],
      kind: LocalDocKind.petDocument,
    );
    expect(api.remote.containsKey('late-del'), isTrue);
    await api.delete(DocumentId('late-del'));
    expect(api.remote.containsKey('late-del'), isFalse);
    await client.flushPending();
    await client.refreshListed();
    expect(api.remote.containsKey('late-del'), isFalse);
  });
}
