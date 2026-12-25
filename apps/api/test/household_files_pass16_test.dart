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
  var failFirst = false;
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
      if (failFirst) throw StateError('put failed');
    }
    await inner.put(key, ciphertext);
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

  test('[REQ-DOC-005] waiter stores when the first put failed and the id is free', () async {
    final gated = _GatePutStore(objects)..failFirst = true;
    final files = handlers(gated);
    final a = await register('waiter-fail@muru.app');
    await seedPet(a);
    final token = a['token'] as String;
    final first = files.upload(
      bearerToken: token,
      documentId: DocumentId('race-fail'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: utf8.encode('%PDF-first'),
      archived: false,
    );
    await gated.firstPutStarted.future;
    final second = files.upload(
      bearerToken: token,
      documentId: DocumentId('race-fail'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: utf8.encode('%PDF-second'),
      archived: false,
    );
    await Future<void>.delayed(const Duration(milliseconds: 40));
    gated.releaseFirstPut.complete();
    await expectLater(first, throwsA(anything));
    final waited = await second;
    expect(waited.status, 200);
    final down = await files.download(
      bearerToken: token,
      documentId: DocumentId('race-fail'),
    );
    expect(down.status, 200);
    expect(down.bytes, utf8.encode('%PDF-second'));
  });

  test('[REQ-DOC-005] retry upload does not restore a confirmed delete of the same id',
      () async {
    final files = handlers(objects);
    final a = await register('retry-tomb@muru.app');
    await seedPet(a);
    final token = a['token'] as String;
    final first = await files.upload(
      bearerToken: token,
      documentId: DocumentId('retry-del'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: utf8.encode('%PDF-one'),
      archived: false,
    );
    expect(first.status, 200);
    final deleted = await files.delete(
      bearerToken: token,
      documentId: DocumentId('retry-del'),
    );
    expect(deleted.status, 200);
    final retry = await files.upload(
      bearerToken: token,
      documentId: DocumentId('retry-del'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: utf8.encode('%PDF-one'),
      archived: false,
      retry: true,
    );
    expect(retry.status, 409);
    final down = await files.download(
      bearerToken: token,
      documentId: DocumentId('retry-del'),
    );
    expect(down.status, 404);
    final again = await files.upload(
      bearerToken: token,
      documentId: DocumentId('retry-del'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: utf8.encode('%PDF-new'),
      archived: false,
    );
    expect(again.status, 200);
  });
}
