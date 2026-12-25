import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:muru_api/muru_api.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:postgres/postgres.dart';
import 'package:test/test.dart';

class _DelayBeforeWriteStore implements ObjectStorePort {
  _DelayBeforeWriteStore(this.inner);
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

/// Pass-5 review: first-store-wins, household-scoped ids, list, store dir.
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

  Future<void> seedPet(
    Map<String, Object?> account, {
    String petId = 'luna',
  }) {
    return store.push(
      rows: [
        SyncRow(
          entityType: 'pet',
          entityId: petId,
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

  test('[REQ-DOC-005] two households can store the same DocumentId', () async {
    final a = await register('hh-a@muru.app');
    final b = await register('hh-b@muru.app');
    await seedPet(a, petId: 'luna-a');
    await seedPet(b, petId: 'luna-b');
    final first = await files.upload(
      bearerToken: a['token'] as String,
      documentId: DocumentId('health-1'),
      petId: PetId('luna-a'),
      mimeType: MimeType.pdf,
      bytes: utf8.encode('%PDF-a'),
      archived: false,
    );
    expect(first.status, 200);
    final second = await files.upload(
      bearerToken: b['token'] as String,
      documentId: DocumentId('health-1'),
      petId: PetId('luna-b'),
      mimeType: MimeType.pdf,
      bytes: utf8.encode('%PDF-b'),
      archived: false,
    );
    expect(second.status, 200);
    expect(second.body['duplicate'], isNot(true));
    final downB = await files.download(
      bearerToken: b['token'] as String,
      documentId: DocumentId('health-1'),
    );
    expect(downB.status, 200);
    expect(downB.bytes, utf8.encode('%PDF-b'));
  });

  test('[REQ-DOC-005] list hides a reserved DocumentId until the object exists', () async {
    final a = await register('list-ghost@muru.app');
    await seedPet(a);
    await store.householdFiles.tryInsertMeta(
      documentId: DocumentId('ghost-1'),
      meta: HouseholdFileMeta(
        householdId: HouseholdId(a['householdId'] as String),
        mimeType: MimeType.pdf,
        sizeBytes: StorageBytes(8),
        petId: PetId('luna'),
        kind: 'petDocument',
      ),
    );
    final listed = await files.list(bearerToken: a['token'] as String);
    expect(listed.status, 200);
    final rows = listed.body['files'] as List<dynamic>;
    expect(
      rows.map((row) => (row as Map)['documentId']),
      isNot(contains('ghost-1')),
    );
  });

  test('[REQ-DOC-005] a later put cannot replace bytes stored by another instance', () async {
    final delayed = _DelayBeforeWriteStore(objects);
    final first = HouseholdFileHandlers(
      auth: auth,
      catalog: store.planCatalog,
      objects: delayed,
      heicConverter: FakeHeicConverter(jpegBytes: utf8.encode('jpeg-bytes')),
      metaStore: store.householdFiles,
      syncStore: store,
    );
    final second = HouseholdFileHandlers(
      auth: auth,
      catalog: store.planCatalog,
      objects: delayed,
      heicConverter: FakeHeicConverter(jpegBytes: utf8.encode('jpeg-bytes')),
      metaStore: store.householdFiles,
      syncStore: store,
    );
    final a = await register('race@muru.app');
    await seedPet(a);
    final token = a['token'] as String;
    final firstUpload = first.upload(
      bearerToken: token,
      documentId: DocumentId('race-1'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: utf8.encode('%PDF-first'),
      archived: false,
    );
    await delayed.firstPutStarted.future;
    final secondUpload = second.upload(
      bearerToken: token,
      documentId: DocumentId('race-1'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: utf8.encode('%PDF-second'),
      archived: false,
    );
    delayed.releaseFirstPut.complete();
    await firstUpload;
    final secondUp = await secondUpload;
    expect(secondUp.status, 200);
    final down = await files.download(
      bearerToken: token,
      documentId: DocumentId('race-1'),
    );
    expect(down.status, 200);
    final firstBytes = utf8.encode('%PDF-first');
    final secondBytes = utf8.encode('%PDF-second');
    expect(down.bytes, anyOf(equals(firstBytes), equals(secondBytes)));
    final kept = down.bytes;
    final later = await files.upload(
      bearerToken: token,
      documentId: DocumentId('race-1'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: utf8.encode('%PDF-later'),
      archived: false,
    );
    expect(later.status, 200);
    final again = await files.download(
      bearerToken: token,
      documentId: DocumentId('race-1'),
    );
    expect(again.bytes, kept);
  });

  test('[REQ-DOC-005] object store directory is required and not system temp', () {
    final src = File('routes/household/files/index.dart').readAsStringSync();
    expect(src, isNot(contains('Directory.systemTemp')));
    expect(src, contains('objectStoreDirFromEnv'));
    final helper = File('lib/src/household_files.dart').readAsStringSync();
    expect(helper, contains('MURU_OBJECT_STORE_DIR'));
    expect(
      () => objectStoreDirFromEnv(const {}),
      throwsA(isA<StateError>()),
    );
    expect(
      objectStoreDirFromEnv(const {'MURU_OBJECT_STORE_DIR': '/var/muru-objects'}),
      '/var/muru-objects',
    );
  });

  test('[REQ-DOC-005] listForHousehold loop has a hard upper bound', () {
    final src = File('lib/src/household_file_meta_store.dart').readAsStringSync();
    final start = src.indexOf('listForHousehold(');
    expect(start, greaterThan(0));
    final slice = src.substring(start, start + 900);
    expect(slice, contains('if (n >= max) break;'));
  });
}
