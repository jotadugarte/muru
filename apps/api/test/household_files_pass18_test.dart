import 'dart:async';
import 'dart:convert';

import 'package:muru_api/muru_api.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:postgres/postgres.dart';
import 'package:test/test.dart';

class _PublishThenGateStore implements ObjectStorePort {
  _PublishThenGateStore(this.inner);
  final MemoryObjectStore inner;
  final Completer<void> firstPutVisible = Completer<void>();
  final Completer<void> releaseFirstPut = Completer<void>();
  var _puts = 0;

  @override
  bool get hasPublicUrl => false;

  @override
  bool get hasUnencryptedSpare => false;

  @override
  Future<void> put(ObjectKey key, List<int> ciphertext) async {
    _puts += 1;
    await inner.put(key, ciphertext);
    if (_puts == 1) {
      firstPutVisible.complete();
      await releaseFirstPut.future;
    }
  }

  @override
  Future<List<int>?> get(ObjectKey key) => inner.get(key);

  @override
  Future<void> delete(ObjectKey key) => inner.delete(key);
}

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

  HouseholdFileHandlers handlers(ObjectStorePort port) {
    return HouseholdFileHandlers(
      auth: auth,
      catalog: store.planCatalog,
      objects: port,
      heicConverter: FakeHeicConverter(jpegBytes: utf8.encode('jpeg-bytes')),
      metaStore: store.householdFiles,
      syncStore: store,
    );
  }

  test('[REQ-DOC-005] duplicate upload is not success while a confirmed delete is in flight',
      () async {
    final gated = _PublishThenGateStore(objects);
    final files = handlers(gated);
    final a = await register('dup-delete@muru.app');
    await seedPet(a);
    final token = a['token'] as String;
    final first = files.upload(
      bearerToken: token,
      documentId: DocumentId('dup-race'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: utf8.encode('%PDF-a'),
      archived: false,
    );
    await gated.firstPutVisible.future;
    final deletedFuture = files.delete(
      bearerToken: token,
      documentId: DocumentId('dup-race'),
    );
    await Future<void>.delayed(const Duration(milliseconds: 40));
    final waiter = files.upload(
      bearerToken: token,
      documentId: DocumentId('dup-race'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: utf8.encode('%PDF-b'),
      archived: false,
    );
    await Future<void>.delayed(const Duration(milliseconds: 40));
    gated.releaseFirstPut.complete();
    final deleted = await deletedFuture;
    final stored = await first;
    final duplicate = await waiter;
    expect(deleted.status, 200);
    expect(stored.status, isNot(200));
    expect(duplicate.status, isNot(200));
    final down = await files.download(
      bearerToken: token,
      documentId: DocumentId('dup-race'),
    );
    expect(down.status, 404);
  });
}
