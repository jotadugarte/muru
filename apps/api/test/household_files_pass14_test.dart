import 'dart:async';
import 'dart:convert';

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

/// Pass-14 review: confirmed delete must beat a late in-flight put.
void main() {
  late HouseholdAuthMemory auth;
  late HouseholdHttpHandlers http;
  late SyncStore store;
  late MemoryObjectStore objects;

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

  test('[REQ-DOC-005] confirmed delete is not undone by a late put of the same id', () async {
    final gated = _GatePutStore(objects);
    final files = HouseholdFileHandlers(
      auth: auth,
      catalog: store.planCatalog,
      objects: gated,
      heicConverter: FakeHeicConverter(jpegBytes: utf8.encode('jpeg-bytes')),
      metaStore: store.householdFiles,
      syncStore: store,
    );
    final a = await register('delete-race@muru.app');
    await seedPet(a);
    final token = a['token'] as String;
    final firstBytes = utf8.encode('%PDF-race');
    final upload = files.upload(
      bearerToken: token,
      documentId: DocumentId('race-del'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: firstBytes,
      archived: false,
    );
    await gated.firstPutStarted.future;
    final deletedFuture = files.delete(
      bearerToken: token,
      documentId: DocumentId('race-del'),
    );
    gated.releaseFirstPut.complete();
    final deleted = await deletedFuture;
    expect(deleted.status, 200);
    await upload;
    final listed = await files.list(bearerToken: token);
    final rows = listed.body['files'] as List<Object?>;
    expect(
      rows.map((row) => (row as Map)['documentId']),
      isNot(contains('race-del')),
    );
    final down = await files.download(
      bearerToken: token,
      documentId: DocumentId('race-del'),
    );
    expect(down.status, 404);
    final again = await files.upload(
      bearerToken: token,
      documentId: DocumentId('race-del'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: utf8.encode('%PDF-new'),
      archived: false,
    );
    expect(again.status, 200);
    final after = await files.download(
      bearerToken: token,
      documentId: DocumentId('race-del'),
    );
    expect(after.bytes, utf8.encode('%PDF-new'));
  });
}
