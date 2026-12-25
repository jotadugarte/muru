import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_mobile/household_file_sync.dart';

class _HoldDownloadApi extends FakeHouseholdFileApi {
  final downloadStarted = Completer<void>();
  final releaseDownload = Completer<void>();

  @override
  Future<List<int>> download(DocumentId id) async {
    final bytes = await super.download(id);
    if (!downloadStarted.isCompleted) downloadStarted.complete();
    await releaseDownload.future;
    return bytes;
  }
}

class _HoldListAndDownloadApi extends FakeHouseholdFileApi {
  final listStarted = Completer<void>();
  final releaseList = Completer<void>();
  final downloadStarted = Completer<void>();
  final releaseDownload = Completer<void>();

  @override
  Future<List<HouseholdFileListing>> list() async {
    final rows = await super.list();
    if (!listStarted.isCompleted) listStarted.complete();
    await releaseList.future;
    return rows;
  }

  @override
  Future<List<int>> download(DocumentId id) async {
    final bytes = await super.download(id);
    if (!downloadStarted.isCompleted) downloadStarted.complete();
    await releaseDownload.future;
    return bytes;
  }
}

void main() {
  test('[REQ-DOC-005] open download after confirmed delete does not restore the local copy',
      () async {
    final api = _HoldDownloadApi();
    final store = LocalDocumentStore(limit: StorageBytes(10 * 1024 * 1024));
    final client = HouseholdFileMobileClient(
      api: api,
      store: store,
      upload: HouseholdDocumentUpload(
        maxFileSizeBytes: StorageBytes(10 * 1024 * 1024),
        heicConverter: FakeHeicConverter(jpegBytes: const [1, 2, 3]),
      ),
    );
    await api.upload(
      id: DocumentId('open-race'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: const [1, 2, 3, 4],
      kind: LocalDocKind.petDocument,
    );
    final opened = client.openRemote(
      id: DocumentId('open-race'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      kind: LocalDocKind.petDocument,
    );
    await api.downloadStarted.future;
    await client.delete(DocumentId('open-race'));
    api.releaseDownload.complete();
    await opened;
    expect(api.remote.containsKey('open-race'), isFalse);
    expect(client.localBytes(DocumentId('open-race')), isNull);
    expect(store.allLocalDocuments(), isEmpty);
  });

  test('[REQ-DOC-005] stale list refresh after delete does not restore the local copy',
      () async {
    final api = _HoldListAndDownloadApi();
    final store = LocalDocumentStore(limit: StorageBytes(10 * 1024 * 1024));
    final client = HouseholdFileMobileClient(
      api: api,
      store: store,
      upload: HouseholdDocumentUpload(
        maxFileSizeBytes: StorageBytes(10 * 1024 * 1024),
        heicConverter: FakeHeicConverter(jpegBytes: const [1, 2, 3]),
      ),
    );
    await api.upload(
      id: DocumentId('list-open'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: const [1, 2, 3, 4],
      kind: LocalDocKind.petDocument,
    );
    final refresh = client.refreshListed();
    await api.listStarted.future;
    api.releaseList.complete();
    await api.downloadStarted.future;
    await client.delete(DocumentId('list-open'));
    api.releaseDownload.complete();
    await refresh;
    expect(api.remote.containsKey('list-open'), isFalse);
    expect(client.localBytes(DocumentId('list-open')), isNull);
    expect(store.allLocalDocuments(), isEmpty);
  });
}
