import 'package:flutter_test/flutter_test.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_household_web/app_bootstrap.dart';
import 'package:muru_household_web/household_web_files.dart';
import 'package:muru_household_web/web_household_screen_files.dart';
import 'package:muru_mobile/household_file_sync.dart';

class _StoreThenTimeoutApi extends FakeHouseholdFileApi {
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
    await super.upload(
      id: id,
      bytes: bytes,
      mimeType: mimeType,
      petId: petId,
      kind: kind,
      retry: retry,
    );
    if (!retry) throw StateError('upload_timeout');
  }

  @override
  Future<bool> exists(DocumentId id) async {
    if (failExists) throw StateError('exists_failed');
    return super.exists(id);
  }
}

void main() {
  test('[REQ-DOC-005] web Add after a failed upload stores the new DocumentId', () async {
    final api = FakeHouseholdFileApi()..failNextUpload = true;
    final client = HouseholdWebFileClient(
      api: api,
      upload: HouseholdDocumentUpload(
        maxFileSizeBytes: StorageBytes(10 * 1024 * 1024),
        heicConverter: FakeHeicConverter(jpegBytes: const [1, 2, 3]),
      ),
    );
    final files = WebHouseholdScreenFiles(client);
    await files.addDocument(
      id: DocumentId('first-id'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: const [0x25, 0x50, 0x44, 0x46],
      kind: LocalDocKind.petDocument,
    );
    expect(client.canRetryAdd, isTrue);
    await files.addDocument(
      id: DocumentId('second-id'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: const [0x25, 0x50, 0x44, 0x46, 1],
      kind: LocalDocKind.petDocument,
    );
    expect(files.lastAddedDocumentId?.value, 'first-id');
    expect(api.remote.containsKey('first-id'), isTrue);
    expect(api.remote.containsKey('second-id'), isFalse);
  });

  test('[REQ-DOC-005] web Primer retry saves metadata for the stored DocumentId', () async {
    final api = _StoreThenTimeoutApi()..failExists = true;
    final boot = HouseholdWebBootstrap(fileApi: api);
    addTearDown(boot.db.close);
    await boot.primer.saveFullProfile(name: 'Luna', species: 'cat');
    await boot.primer.addLocalDoc(sizeBytes: 20);
    expect(api.remote, hasLength(1));
    final storedId = api.remote.keys.single;
    api.failExists = false;
    await boot.primer.addLocalDoc(sizeBytes: 20);
    expect(api.remote.keys, [storedId]);
    expect(boot.primer.lastDocId?.value, storedId);
    final docs = await boot.repo.documentsFor(boot.primer.selectedPetId!);
    expect(docs.map((doc) => doc.id.value), contains(storedId));
    expect(docs.any((doc) => doc.id.value != storedId), isFalse);
  });
}
