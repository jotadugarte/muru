import 'package:flutter_test/flutter_test.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_mobile/household_file_sync.dart';

/// REQ-DOC-001 / REQ-DOC-005
void main() {
  late FakeHouseholdFileApi api;
  late HouseholdFileMobileClient client;

  setUp(() {
    api = FakeHouseholdFileApi();
    client = HouseholdFileMobileClient(
      api: api,
      store: LocalDocumentStore(limit: StorageBytes(10 * 1024 * 1024)),
      upload: HouseholdDocumentUpload(
        maxFileSizeBytes: StorageBytes(10 * 1024 * 1024),
        heicConverter: FakeHeicConverter(jpegBytes: const [1, 2, 3]),
      ),
    );
  });

  test('[REQ-DOC-005] app keeps a local copy and stores a downloaded file', () async {
    api.remote['d-remote'] = const [9, 9, 9];
    await client.openRemote(
      id: DocumentId('d-remote'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      kind: LocalDocKind.petDocument,
    );
    expect(client.localBytes(DocumentId('d-remote')), const [9, 9, 9]);
    expect(client.store.documentsFor(PetId('luna')), isNotEmpty);
  });

  test('[REQ-DOC-005] offline add stays pending and uploads later', () async {
    client.online = false;
    await client.add(
      id: DocumentId('d1'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: const [1, 2, 3, 4],
      kind: LocalDocKind.petDocument,
    );
    expect(client.pendingUploads, isNotEmpty);
    expect(api.remote.containsKey('d1'), isFalse);
    client.online = true;
    await client.flushPending();
    expect(api.remote['d1'], const [1, 2, 3, 4]);
    expect(client.pendingUploads, isEmpty);
  });

  test('[REQ-DOC-005] offline delete stays pending', () async {
    client.online = true;
    await client.add(
      id: DocumentId('d1'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: const [1, 2, 3, 4],
      kind: LocalDocKind.petDocument,
    );
    client.online = false;
    await client.delete(DocumentId('d1'));
    expect(client.store.documentsFor(PetId('luna')), isEmpty);
    expect(client.pendingDeletes, contains('d1'));
    client.online = true;
    await client.flushPending();
    expect(api.deleted, contains('d1'));
  });

  test('[REQ-DOC-005] failed upload retries with a warning', () async {
    api.failNextUpload = true;
    await client.add(
      id: DocumentId('d1'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: const [1, 2, 3, 4],
      kind: LocalDocKind.petDocument,
    );
    expect(client.warning, isNotNull);
    expect(client.pendingUploads, isNotEmpty);
  });

  test('[REQ-DOC-005] first online uploads leftover local files without duplicating id',
      () async {
    client.store.add(
      LocalDocument(
        id: DocumentId('old'),
        petId: PetId('luna'),
        mimeType: MimeType.pdf,
        path: FilePath('/old.pdf'),
        size: StorageBytes(4),
        kind: LocalDocKind.petDocument,
      ),
    );
    client.rememberLocalBytes(DocumentId('old'), const [1, 2, 3, 4]);
    api.remote['old'] = const [1, 2, 3, 4];
    await client.uploadLeftovers();
    expect(api.uploadCount['old'] ?? 0, 0);
    client.rememberLocalBytes(DocumentId('left'), const [5, 6]);
    client.store.add(
      LocalDocument(
        id: DocumentId('left'),
        petId: PetId('luna'),
        mimeType: MimeType.pdf,
        path: FilePath('/left.pdf'),
        size: StorageBytes(2),
        kind: LocalDocKind.petDocument,
      ),
    );
    await client.uploadLeftovers();
    expect(api.remote['left'], const [5, 6]);
  });

  test('[REQ-DOC-006] oversize wrong type and HEIC-fail do not stay pending', () async {
    await client.add(
      id: DocumentId('big'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: List<int>.filled(10 * 1024 * 1024 + 1, 1),
      kind: LocalDocKind.petDocument,
    );
    expect(client.pendingUploads, isEmpty);
    expect(client.warning, contains('10 MB'));

    await client.add(
      id: DocumentId('gif'),
      petId: PetId('luna'),
      mimeTypeWire: 'gif',
      bytes: const [1, 2],
      kind: LocalDocKind.petDocument,
    );
    expect(client.pendingUploads, isEmpty);

    client = HouseholdFileMobileClient(
      api: api,
      store: LocalDocumentStore(limit: StorageBytes(10 * 1024 * 1024)),
      upload: HouseholdDocumentUpload(
        maxFileSizeBytes: StorageBytes(10 * 1024 * 1024),
        heicConverter: FailingHeicConverter(),
      ),
    );
    await client.add(
      id: DocumentId('heic'),
      petId: PetId('luna'),
      mimeType: MimeType.heic,
      bytes: const [1, 2, 3],
      kind: LocalDocKind.petDocument,
    );
    expect(client.pendingUploads, isEmpty);
    expect(api.remote['heic'], isNotNull);
  });

  test('[REQ-DOC-005] failed online delete queues a pending delete', () async {
    await client.add(
      id: DocumentId('d-keep'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: const [1, 2, 3, 4],
      kind: LocalDocKind.petDocument,
    );
    api.failNextDelete = true;
    await client.delete(DocumentId('d-keep'));
    expect(client.localBytes(DocumentId('d-keep')), isNull);
    expect(client.pendingDeletes, contains('d-keep'));
    expect(client.warning, isNotNull);
  });

  test('[REQ-DOC-007] oversize notice uses the catalog cap', () async {
    client = HouseholdFileMobileClient(
      api: api,
      store: LocalDocumentStore(limit: StorageBytes(2 * 1024 * 1024)),
      upload: HouseholdDocumentUpload(
        maxFileSizeBytes: StorageBytes(2 * 1024 * 1024),
        heicConverter: FakeHeicConverter(jpegBytes: const [1, 2, 3]),
      ),
    );
    await client.add(
      id: DocumentId('big2'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: List<int>.filled(2 * 1024 * 1024 + 1, 1),
      kind: LocalDocKind.petDocument,
    );
    expect(client.warning, isNot(contains('10 MB')));
    expect(client.warning, contains('2'));
  });

  test('[REQ-DOC-005] refreshListed copies remote household files into the phone store',
      () async {
    await api.upload(
      id: DocumentId('from-web'),
      bytes: const [0x25, 0x50, 0x44, 0x46],
      mimeType: MimeType.pdf,
      petId: PetId('luna'),
    );
    await client.refreshListed();
    expect(
      client.store.allLocalDocuments().map((d) => d.id.value),
      contains('from-web'),
    );
  });

  test('[REQ-DOC-005] permanent upload reject is not left pending', () async {
    api.rejectNextUpload = true;
    await client.add(
      id: DocumentId('rej-1'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: const [1, 2, 3, 4],
      kind: LocalDocKind.petDocument,
    );
    expect(client.pendingUploads, isEmpty);
    expect(client.warning, isNotNull);
  });

  test('[REQ-SAL-007] refreshListed keeps a remote health file in the health vault', () async {
    await api.upload(
      id: DocumentId('health-remote'),
      bytes: const [0x25, 0x50, 0x44, 0x46],
      mimeType: MimeType.pdf,
      petId: PetId('luna'),
      kind: LocalDocKind.health,
    );
    await client.refreshListed();
    expect(
      client.store.healthVaultFor(PetId('luna')).map((d) => d.id.value),
      contains('health-remote'),
    );
  });

  test('[REQ-DOC-005] delete treats a missing remote file as already gone', () async {
    await client.add(
      id: DocumentId('gone-remote'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: const [1, 2, 3, 4],
      kind: LocalDocKind.petDocument,
    );
    api.remote.remove('gone-remote');
    await client.delete(DocumentId('gone-remote'));
    expect(client.localBytes(DocumentId('gone-remote')), isNull);
    expect(client.store.documentsFor(PetId('luna')), isEmpty);
    expect(client.warning, isNull);
  });

  test('[REQ-DOC-007] openRemote keeps an already stored file after the cap is lowered',
      () async {
    final big = List<int>.filled(12, 1);
    api.remote['big-stored'] = big;
    api.remotePets['big-stored'] = PetId('luna');
    api.remoteMimes['big-stored'] = MimeType.pdf;
    client.store.applyPlanMaxFileSize(StorageBytes(10));
    await client.openRemote(
      id: DocumentId('big-stored'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      kind: LocalDocKind.petDocument,
    );
    expect(client.localBytes(DocumentId('big-stored')), big);
    expect(
      client.store.documentsFor(PetId('luna')).map((d) => d.id.value),
      contains('big-stored'),
    );
  });
}
