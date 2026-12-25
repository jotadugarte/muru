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

  test('[REQ-DOC-005] pull still returns this household after 1000 other-household rows',
      () async {
    const other = 1000;
    for (var i = 0; i < other; i++) {
      await store.push(
        rows: [
          SyncRow(
            entityType: 'pet',
            entityId: 'other-$i',
            payload: {
              'name': 'Other',
              'householdId': 'h-other',
            },
            writtenAt: DateTime.utc(2026, 12, 1),
            revision: 1,
          ),
        ],
      );
    }
    await store.push(
      rows: [
        SyncRow(
          entityType: 'pet',
          entityId: 'mine-pet',
          payload: {
            'name': 'Mine',
            'householdId': 'h-mine',
          },
          writtenAt: DateTime.utc(2026, 12, 1),
          revision: 1,
        ),
      ],
    );
    final pulled = await store.pull(
      afterRevision: 0,
      householdId: HouseholdId('h-mine'),
    );
    final mine = [
      for (final row in pulled.rows)
        if (row.payload['householdId'] == 'h-mine') row,
    ];
    expect(mine, isNotEmpty);
  });

  test('[REQ-DOC-007] a deleted in-flight upload does not keep its pace hit', () async {
    final gate = _GatePutStore(objects);
    final files = HouseholdFileHandlers(
      auth: auth,
      catalog: store.planCatalog,
      objects: gate,
      heicConverter: FakeHeicConverter(jpegBytes: utf8.encode('jpeg-bytes')),
      paceMaxFiles: 1,
      metaStore: store.householdFiles,
      syncStore: store,
    );
    final a = await register('pace-deleted@muru.app');
    await store.push(
      rows: [
        SyncRow(
          entityType: 'pet',
          entityId: 'luna',
          payload: {
            'name': 'Luna',
            'archived': false,
            'householdId': a['householdId'],
          },
          writtenAt: DateTime.utc(2026, 12, 1),
          revision: 1,
        ),
      ],
    );
    final token = a['token'] as String;
    final upload = files.upload(
      bearerToken: token,
      documentId: DocumentId('pace-del'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: utf8.encode('%PDF-pace-del'),
      archived: false,
    );
    await gate.firstPutStarted.future;
    final deleted = await files.delete(
      bearerToken: token,
      documentId: DocumentId('pace-del'),
    );
    expect(deleted.status, anyOf(200, 404));
    gate.releaseFirstPut.complete();
    final stored = await upload;
    expect(stored.status, 409);
    final next = await files.upload(
      bearerToken: token,
      documentId: DocumentId('pace-next'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: utf8.encode('%PDF-pace-next'),
      archived: false,
    );
    expect(next.status, 200);
  });
}
