import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_mobile/household_file_sync.dart';

class _HoldFirstUploadApi extends FakeHouseholdFileApi {
  final started = Completer<void>();
  final release = Completer<void>();

  @override
  Future<void> upload({
    required DocumentId id,
    required List<int> bytes,
    required MimeType mimeType,
    PetId? petId,
    LocalDocKind kind = LocalDocKind.petDocument,
    bool retry = false,
  }) async {
    if (!started.isCompleted) started.complete();
    await release.future;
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
  test('[REQ-DOC-005] confirmed delete is not undone by the first in-flight upload', () async {
    final api = _HoldFirstUploadApi();
    final client = HouseholdFileMobileClient(
      api: api,
      store: LocalDocumentStore(limit: StorageBytes(10 * 1024 * 1024)),
      upload: HouseholdDocumentUpload(
        maxFileSizeBytes: StorageBytes(10 * 1024 * 1024),
        heicConverter: FakeHeicConverter(jpegBytes: const [1, 2, 3]),
      ),
    );
    final add = client.add(
      id: DocumentId('race-del'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: const [1, 2, 3, 4],
      kind: LocalDocKind.petDocument,
    );
    await api.started.future;
    final deleted = client.delete(DocumentId('race-del'));
    api.release.complete();
    await add;
    await deleted;
    expect(api.remote.containsKey('race-del'), isFalse);
    expect(client.localBytes(DocumentId('race-del')), isNull);
    expect(client.pendingUploads, isEmpty);
  });
}
