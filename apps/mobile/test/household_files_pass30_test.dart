import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_mobile/household_file_sync.dart';

class _HoldHeicHydrateApi extends FakeHouseholdFileApi {
  final uploadStarted = Completer<void>();
  final releaseUpload = Completer<void>();
  final downloadStarted = Completer<void>();
  final releaseDownload = Completer<void>();

  @override
  Future<void> upload({
    required DocumentId id,
    required List<int> bytes,
    required MimeType mimeType,
    PetId? petId,
    LocalDocKind kind = LocalDocKind.petDocument,
    bool retry = false,
  }) async {
    if (!uploadStarted.isCompleted) uploadStarted.complete();
    await releaseUpload.future;
    await super.upload(
      id: id,
      bytes: bytes,
      mimeType: mimeType,
      petId: petId,
      kind: kind,
      retry: retry,
    );
  }

  @override
  Future<List<int>> download(DocumentId id) async {
    final bytes = await super.download(id);
    if (!downloadStarted.isCompleted) downloadStarted.complete();
    await releaseDownload.future;
    return bytes;
  }
}

List<int> _heicBytes() => const [
      0x00, 0x00, 0x00, 0x18, 0x66, 0x74, 0x79, 0x70, 0x68, 0x65, 0x69, 0x63,
    ];

void main() {
  test('[REQ-DOC-006] HEIC hydrate after delete does not restore the local copy', () async {
    final api = _HoldHeicHydrateApi();
    final store = LocalDocumentStore(limit: StorageBytes(10 * 1024 * 1024));
    final client = HouseholdFileMobileClient(
      api: api,
      store: store,
      upload: HouseholdDocumentUpload(
        maxFileSizeBytes: StorageBytes(10 * 1024 * 1024),
        heicConverter: FailingHeicConverter(),
      ),
    );
    final add = client.add(
      id: DocumentId('heic-race'),
      petId: PetId('luna'),
      mimeType: MimeType.heic,
      bytes: _heicBytes(),
      kind: LocalDocKind.petDocument,
    );
    await api.uploadStarted.future;
    final deleted = client.delete(DocumentId('heic-race'));
    api.releaseUpload.complete();
    await Future.any<void>([
      api.downloadStarted.future,
      deleted.then((_) {}),
    ]);
    api.releaseDownload.complete();
    await add;
    await deleted;
    expect(api.remote.containsKey('heic-race'), isFalse);
    expect(client.localBytes(DocumentId('heic-race')), isNull);
    expect(store.allLocalDocuments(), isEmpty);
  });
}
