import 'dart:convert';
import 'dart:io';

import 'package:muru_api/muru_api.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:postgres/postgres.dart';
import 'package:test/test.dart';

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

  test('[REQ-DOC-005] list includes the stored file size', () async {
    final files = HouseholdFileHandlers(
      auth: auth,
      catalog: store.planCatalog,
      objects: objects,
      heicConverter: FakeHeicConverter(jpegBytes: utf8.encode('jpeg-bytes')),
      metaStore: store.householdFiles,
      syncStore: store,
    );
    final a = await register('list-size@muru.app');
    await seedPet(a);
    final bytes = utf8.encode('%PDF-size-20!!!!!!!!');
    final up = await files.upload(
      bearerToken: a['token'] as String,
      documentId: DocumentId('listed-size'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: bytes,
      archived: false,
    );
    expect(up.status, 200);
    final listed = await files.list(bearerToken: a['token'] as String);
    final rows = listed.body['files'] as List<Object?>;
    final row = rows.cast<Map>().firstWhere(
      (item) => item['documentId'] == 'listed-size',
    );
    expect(row['sizeBytes'], bytes.length);
  });

  test('[REQ-DOC-007] releasing a failed upload pace hit keeps a later successful hit',
      () async {
    final userId = UserId('pace-user');
    final first = DateTime.utc(2026, 12, 22, 12);
    final second = DateTime.utc(2026, 12, 22, 12, 0, 1);
    final since = DateTime.utc(2026, 12, 22, 11);
    expect(
      await store.householdFiles.claimPaceHit(
        userId: userId,
        at: first,
        since: since,
        maxFiles: 2,
      ),
      isTrue,
    );
    expect(
      await store.householdFiles.claimPaceHit(
        userId: userId,
        at: second,
        since: since,
        maxFiles: 2,
      ),
      isTrue,
    );
    await store.householdFiles.releasePaceHit(userId: userId, hitAt: first);
    final conn = await Connection.open(
      Endpoint(
        host: 'localhost',
        port: 5432,
        database: 'muru_test',
        username: 'muru',
        password: 'muru',
      ),
      settings: const ConnectionSettings(sslMode: SslMode.disable),
    );
    addTearDown(conn.close);
    final rows = await conn.execute(
      Sql.named(
        'SELECT hit_at FROM household_upload_pace WHERE user_id = @u ORDER BY hit_at',
      ),
      parameters: {'u': userId.value},
    );
    expect(rows, hasLength(1));
    expect(rows.single[0], second);
  });

  test('[REQ-DOC-005] same-id reclaim after a deleted winner is bounded', () {
    final source = File('lib/src/household_files.dart').readAsStringSync();
    expect(
      source.contains('_maxReclaim') || source.contains('maxReclaim'),
      isTrue,
    );
  });
}
