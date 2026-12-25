import 'dart:async';
import 'dart:convert';

import 'package:muru_api/muru_api.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:postgres/postgres.dart';
import 'package:test/test.dart';

class _FailFirstPutStore implements ObjectStorePort {
  _FailFirstPutStore(this.inner);
  final MemoryObjectStore inner;
  var _puts = 0;

  @override
  bool get hasPublicUrl => false;

  @override
  bool get hasUnencryptedSpare => false;

  @override
  Future<void> put(ObjectKey key, List<int> ciphertext) async {
    _puts += 1;
    if (_puts == 1) throw StateError('put failed');
    await inner.put(key, ciphertext);
  }

  @override
  Future<List<int>?> get(ObjectKey key) => inner.get(key);

  @override
  Future<void> delete(ObjectKey key) => inner.delete(key);
}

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

  test('[REQ-DOC-005] simultaneous same-id upload stores when the first put fails', () async {
    final files = handlers(_FailFirstPutStore(objects));
    final a = await register('simul-fail@muru.app');
    await seedPet(a);
    final token = a['token'] as String;
    Future<({int status, Map<String, Object?> body, List<int>? bytes})?>
        attempt(List<int> bytes) async {
      try {
        return await files.upload(
          bearerToken: token,
          documentId: DocumentId('simul-fail'),
          petId: PetId('luna'),
          mimeType: MimeType.pdf,
          bytes: bytes,
          archived: false,
        );
      } catch (_) {
        return null;
      }
    }

    final results = await Future.wait([
      attempt(utf8.encode('%PDF-a')),
      attempt(utf8.encode('%PDF-b')),
    ]);
    expect(results.any((row) => row?.status == 200), isTrue);
    final down = await files.download(
      bearerToken: token,
      documentId: DocumentId('simul-fail'),
    );
    expect(down.status, 200);
  });

  test('[REQ-DOC-005] in-flight upload reports deleted when a confirmed delete wins',
      () async {
    final gated = _GatePutStore(objects);
    final files = handlers(gated);
    final a = await register('late-put-409@muru.app');
    await seedPet(a);
    final token = a['token'] as String;
    final upload = files.upload(
      bearerToken: token,
      documentId: DocumentId('race-status'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: utf8.encode('%PDF-late'),
      archived: false,
    );
    await gated.firstPutStarted.future;
    final deletedFuture = files.delete(
      bearerToken: token,
      documentId: DocumentId('race-status'),
    );
    await Future<void>.delayed(const Duration(milliseconds: 40));
    gated.releaseFirstPut.complete();
    final deleted = await deletedFuture;
    expect(deleted.status, 200);
    final stored = await upload;
    expect(stored.status, 409);
    final down = await files.download(
      bearerToken: token,
      documentId: DocumentId('race-status'),
    );
    expect(down.status, 404);
  });
}
