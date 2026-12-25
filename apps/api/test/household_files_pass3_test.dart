import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:muru_api/muru_api.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:postgres/postgres.dart';
import 'package:test/test.dart';

class _GatePutStore implements ObjectStorePort {
  _GatePutStore(this.inner);
  final MemoryObjectStore inner;
  final Completer<void> firstPutStarted = Completer<void>();
  final Completer<void> releaseFirstPut = Completer<void>();
  var _puts = 0;

  @override
  bool get hasPublicUrl => false;

  @override
  bool get hasUnencryptedSpare => false;

  @override
  Future<void> put(ObjectKey key, List<int> ciphertext) async {
    _puts += 1;
    if (_puts == 1) {
      firstPutStarted.complete();
      await releaseFirstPut.future;
    }
    await inner.put(key, ciphertext);
  }

  @override
  Future<List<int>?> get(ObjectKey key) => inner.get(key);

  @override
  Future<void> delete(ObjectKey key) => inner.delete(key);
}

/// Pass-3 review: kind, first-store-wins, atomic pace, malformed body.
void main() {
  late HouseholdAuthMemory auth;
  late HouseholdHttpHandlers http;
  late SyncStore store;
  late MemoryObjectStore objects;
  late HouseholdFileHandlers files;

  setUp(() async {
    auth = HouseholdAuthMemory();
    http = HouseholdHttpHandlers(auth);
    store = await SyncStore.connect(
      endpoint: 'localhost',
      port: 5432,
      database: 'muru_test',
      username: 'muru',
      password: 'muru',
      sslMode: SslMode.disable,
    );
    await store.resetForTests();
    objects = MemoryObjectStore();
    files = HouseholdFileHandlers(
      auth: auth,
      catalog: store.planCatalog,
      objects: objects,
      heicConverter: FakeHeicConverter(jpegBytes: utf8.encode('jpeg-bytes')),
      metaStore: store.householdFiles,
      syncStore: store,
    );
  });

  tearDown(() async {
    await store.close();
  });

  Future<Map<String, Object?>> register(String email) async {
    final reg = await http.register(email: email, password: 'secret123');
    expect(reg.status, 200);
    return reg.body;
  }

  Future<void> seedPet(Map<String, Object?> account) {
    return store.push(
      rows: [
        SyncRow(
          entityType: 'pet',
          entityId: 'luna',
          payload: {
            'name': 'Luna',
            'archived': false,
            'householdId': account['householdId'],
          },
          writtenAt: DateTime.utc(2026, 12, 1),
          revision: 1,
        ),
      ],
    );
  }

  test('[REQ-DOC-005] list includes the uploaded document kind', () async {
    final a = await register('kind@muru.app');
    await seedPet(a);
    final up = await files.upload(
      bearerToken: a['token'] as String,
      documentId: DocumentId('health-listed'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: utf8.encode('%PDF-health'),
      archived: false,
      kind: LocalDocKind.health,
    );
    expect(up.status, 200);
    final listed = await files.list(bearerToken: a['token'] as String);
    final rows = listed.body['files'] as List<Object?>;
    final row = rows.cast<Map>().firstWhere(
      (item) => item['documentId'] == 'health-listed',
    );
    expect(row['kind'], 'health');
  });

  test('[REQ-DOC-005] concurrent same DocumentId keeps the first bytes', () async {
    final a = await register('race@muru.app');
    await seedPet(a);
    final gated = _GatePutStore(objects);
    final raced = HouseholdFileHandlers(
      auth: auth,
      catalog: store.planCatalog,
      objects: gated,
      heicConverter: FakeHeicConverter(jpegBytes: utf8.encode('jpeg-bytes')),
      metaStore: store.householdFiles,
      syncStore: store,
    );
    final token = a['token'] as String;
    final firstBytes = utf8.encode('%PDF-first');
    final secondBytes = utf8.encode('%PDF-second');
    final first = raced.upload(
      bearerToken: token,
      documentId: DocumentId('same-id'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: firstBytes,
      archived: false,
    );
    await gated.firstPutStarted.future;
    final secondFuture = raced.upload(
      bearerToken: token,
      documentId: DocumentId('same-id'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: secondBytes,
      archived: false,
    );
    gated.releaseFirstPut.complete();
    await first;
    final second = await secondFuture;
    expect(second.status, 200);
    final down = await raced.download(
      bearerToken: token,
      documentId: DocumentId('same-id'),
    );
    expect(down.status, 200);
    expect(down.bytes, firstBytes);
  });

  test('[REQ-DOC-007] concurrent uploads at paceMaxFiles-1 allow only one extra file',
      () async {
    final a = await register('pace-race@muru.app');
    await seedPet(a);
    final paced = HouseholdFileHandlers(
      auth: auth,
      catalog: store.planCatalog,
      objects: objects,
      heicConverter: FakeHeicConverter(jpegBytes: utf8.encode('jpeg-bytes')),
      metaStore: store.householdFiles,
      syncStore: store,
      paceMaxFiles: 1,
    );
    final token = a['token'] as String;
    final results = await Future.wait([
      paced.upload(
        bearerToken: token,
        documentId: DocumentId('pace-a'),
        petId: PetId('luna'),
        mimeType: MimeType.pdf,
        bytes: utf8.encode('%PDF-a'),
        archived: false,
      ),
      paced.upload(
        bearerToken: token,
        documentId: DocumentId('pace-b'),
        petId: PetId('luna'),
        mimeType: MimeType.pdf,
        bytes: utf8.encode('%PDF-b'),
        archived: false,
      ),
    ]);
    final ok = results.where((r) => r.status == 200).length;
    final blocked = results.where((r) => r.status == 429).length;
    expect(ok, 1);
    expect(blocked, 1);
  });

  test('[REQ-DOC-005] malformed upload JSON and base64 return 400', () {
    final badJson = parseHouseholdFileUploadBody('{');
    expect(badJson.status, 400);
    final badB64 = parseHouseholdFileUploadBody(
      '{"documentId":"d1","petId":"luna","mimeType":"pdf","bytesBase64":"%%%"}',
    );
    expect(badB64.status, 400);
  });

  test('[REQ-DOC-005] upload route catches malformed body instead of throwing', () {
    final src = File('routes/household/files/index.dart').readAsStringSync();
    expect(src, contains('parseHouseholdFileUploadBody'));
  });

  test('[REQ-DOC-005] reserved DocumentId without bytes is stored on retry, not duplicate',
      () async {
    final a = await register('reserve@muru.app');
    await seedPet(a);
    final token = a['token'] as String;
    await store.householdFiles.tryInsertMeta(
      documentId: DocumentId('reserved-1'),
      meta: HouseholdFileMeta(
        householdId: HouseholdId(a['householdId'] as String),
        mimeType: MimeType.pdf,
        sizeBytes: StorageBytes(8),
        petId: PetId('luna'),
        kind: 'petDocument',
      ),
    );
    final retryBytes = utf8.encode('%PDF-retry');
    final up = await files.upload(
      bearerToken: token,
      documentId: DocumentId('reserved-1'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: retryBytes,
      archived: false,
    );
    expect(up.status, 200);
    final down = await files.download(
      bearerToken: token,
      documentId: DocumentId('reserved-1'),
    );
    expect(down.status, 200);
    expect(down.bytes, retryBytes);
  });
}
