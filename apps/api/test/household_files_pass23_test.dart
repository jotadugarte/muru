import 'dart:convert';

import 'package:muru_api/muru_api.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:postgres/postgres.dart';
import 'package:test/test.dart';

class _StuckDeleteStore implements ObjectStorePort {
  _StuckDeleteStore(this.inner);
  final MemoryObjectStore inner;

  @override
  bool get hasPublicUrl => false;

  @override
  bool get hasUnencryptedSpare => false;

  @override
  Future<void> put(ObjectKey key, List<int> ciphertext) =>
      inner.put(key, ciphertext);

  @override
  Future<List<int>?> get(ObjectKey key) => inner.get(key);

  @override
  Future<void> delete(ObjectKey key) async {}
}

void main() {
  late HouseholdAuthMemory auth;
  late HouseholdHttpHandlers http;
  late SyncStore store;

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
  });

  tearDown(() async {
    await store.close();
  });

  test('[REQ-DOC-005] delete is not success while the object is still stored', () async {
    final objects = _StuckDeleteStore(MemoryObjectStore());
    final files = HouseholdFileHandlers(
      auth: auth,
      catalog: store.planCatalog,
      objects: objects,
      heicConverter: FakeHeicConverter(jpegBytes: utf8.encode('jpeg-bytes')),
      metaStore: store.householdFiles,
      syncStore: store,
    );
    final reg = await http.register(
      email: 'stuck-del@muru.app',
      password: 'secret123',
    );
    expect(reg.status, 200);
    await store.push(
      rows: [
        SyncRow(
          entityType: 'pet',
          entityId: 'luna',
          payload: {
            'name': 'Luna',
            'archived': false,
            'householdId': reg.body['householdId'],
          },
          writtenAt: DateTime.utc(2026, 12, 1),
          revision: 1,
        ),
      ],
    );
    final token = reg.body['token'] as String;
    final up = await files.upload(
      bearerToken: token,
      documentId: DocumentId('stuck-del'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: utf8.encode('%PDF-stuck'),
      archived: false,
    );
    expect(up.status, 200);
    final deleted = await files.delete(
      bearerToken: token,
      documentId: DocumentId('stuck-del'),
    );
    expect(deleted.status, isNot(200));
    final listed = await files.list(bearerToken: token);
    final rows = listed.body['files'] as List<Object?>;
    expect(
      rows.cast<Map>().any((item) => item['documentId'] == 'stuck-del'),
      isTrue,
    );
  });
}
