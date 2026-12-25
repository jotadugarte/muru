import 'dart:async';
import 'dart:convert';

import 'package:muru_api/muru_api.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:postgres/postgres.dart';
import 'package:test/test.dart';

class _GateHeicConverter implements HeicConverter {
  final Completer<void> started = Completer<void>();
  final Completer<void> release = Completer<void>();

  @override
  Future<List<int>> toJpeg(List<int> heicBytes) async {
    started.complete();
    await release.future;
    return utf8.encode('jpeg-bytes');
  }
}

class _FailPutStore implements ObjectStorePort {
  _FailPutStore(this.inner);
  final MemoryObjectStore inner;
  var failNext = true;

  @override
  bool get hasPublicUrl => false;

  @override
  bool get hasUnencryptedSpare => false;

  @override
  Future<void> put(ObjectKey key, List<int> ciphertext) async {
    if (failNext) {
      failNext = false;
      throw StateError('put failed');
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

  test('[REQ-DOC-005] delete before metadata claim keeps the later upload from storing',
      () async {
    final gate = _GateHeicConverter();
    final files = HouseholdFileHandlers(
      auth: auth,
      catalog: store.planCatalog,
      objects: objects,
      heicConverter: gate,
      metaStore: store.householdFiles,
      syncStore: store,
    );
    final a = await register('preclaim-del@muru.app');
    await seedPet(a);
    final token = a['token'] as String;
    final upload = files.upload(
      bearerToken: token,
      documentId: DocumentId('preclaim'),
      petId: PetId('luna'),
      mimeType: MimeType.heic,
      bytes: const [1, 2, 3, 4],
      archived: false,
    );
    await gate.started.future;
    final deleted = await files.delete(
      bearerToken: token,
      documentId: DocumentId('preclaim'),
    );
    expect(deleted.status, anyOf(200, 404));
    gate.release.complete();
    final stored = await upload;
    expect(stored.status, isNot(200));
    final down = await files.download(
      bearerToken: token,
      documentId: DocumentId('preclaim'),
    );
    expect(down.status, 404);
  });

  test('[REQ-DOC-007] failed object put does not consume an upload pace hit', () async {
    final files = HouseholdFileHandlers(
      auth: auth,
      catalog: store.planCatalog,
      objects: _FailPutStore(objects),
      heicConverter: FakeHeicConverter(jpegBytes: utf8.encode('jpeg-bytes')),
      paceMaxFiles: 1,
      metaStore: store.householdFiles,
      syncStore: store,
    );
    final a = await register('pace-fail@muru.app');
    await seedPet(a);
    final token = a['token'] as String;
    try {
      await files.upload(
        bearerToken: token,
        documentId: DocumentId('pace-fail'),
        petId: PetId('luna'),
        mimeType: MimeType.pdf,
        bytes: utf8.encode('%PDF-a'),
        archived: false,
      );
    } catch (_) {}
    final stored = await files.upload(
      bearerToken: token,
      documentId: DocumentId('pace-ok'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: utf8.encode('%PDF-b'),
      archived: false,
    );
    expect(stored.status, 200);
  });
}
