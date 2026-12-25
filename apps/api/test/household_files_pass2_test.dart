import 'dart:convert';
import 'dart:io';

import 'package:muru_api/muru_api.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:postgres/postgres.dart';
import 'package:test/test.dart';

/// Pass-2 review: household file gates, list, pace, keys. REQ-DOC-005 / REQ-DOC-007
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

  Future<void> seedPet({
    required String householdId,
    String petId = 'luna',
    bool archived = false,
  }) async {
    await store.push(
      rows: [
        SyncRow(
          entityType: 'pet',
          entityId: petId,
          payload: {
            'name': 'Luna',
            'archived': archived,
            'householdId': householdId,
          },
          writtenAt: DateTime.utc(2026, 12, 1),
          revision: 1,
        ),
      ],
    );
  }

  test('[REQ-DOC-005] path traversal documentId is rejected', () async {
    final a = await register('trav@muru.app');
    await seedPet(householdId: a['householdId'] as String);
    final up = await files.upload(
      bearerToken: a['token'] as String,
      documentId: DocumentId('../../outside'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: utf8.encode('%PDF-x'),
      archived: false,
    );
    expect(up.status, 400);
    final root = Directory.systemTemp.createTempSync('muru-trav-');
    addTearDown(() => root.deleteSync(recursive: true));
    final disk = FileObjectStore(root);
    expect(
      () => disk.put(
        ObjectKey.forDocument(
          householdId: HouseholdId(a['householdId'] as String),
          documentId: DocumentId('../../outside'),
        ),
        const [1, 2, 3],
      ),
      throwsA(anything),
    );
  });

  test('[REQ-SYNC-001] upload without a synced pet row is denied', () async {
    final a = await register('nopet@muru.app');
    final up = await files.upload(
      bearerToken: a['token'] as String,
      documentId: DocumentId('d-nopet'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: utf8.encode('%PDF-x'),
      archived: false,
    );
    expect(up.status, 403);
  });

  test('[REQ-DOC-005] upload for another household pet is denied', () async {
    final a = await register('own@muru.app');
    final b = await register('otherhh@muru.app');
    await seedPet(householdId: b['householdId'] as String);
    final up = await files.upload(
      bearerToken: a['token'] as String,
      documentId: DocumentId('d-cross'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: utf8.encode('%PDF-x'),
      archived: false,
    );
    expect(up.status, 403);
  });

  test('[REQ-PET-003] delete with empty stored pet_id still rejects archived pet', () async {
    final a = await register('emptypet@muru.app');
    final hid = a['householdId'] as String;
    await seedPet(householdId: hid, archived: false);
    final up = await files.upload(
      bearerToken: a['token'] as String,
      documentId: DocumentId('legacy'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: utf8.encode('%PDF-legacy'),
      archived: false,
    );
    expect(up.status, 200);
    await store.debugQuery(
      "UPDATE household_file_meta SET pet_id = '' WHERE document_id = 'legacy'",
    );
    await store.push(
      rows: [
        SyncRow(
          entityType: 'local_document_meta',
          entityId: 'legacy',
          payload: {
            'petId': 'luna',
            'mimeType': 'pdf',
            'path': '/legacy.pdf',
            'sizeBytes': 12,
            'kind': 'petDocument',
          },
          writtenAt: DateTime.utc(2026, 12, 2),
          revision: 2,
        ),
      ],
    );
    await store.push(
      rows: [
        SyncRow(
          entityType: 'pet',
          entityId: 'luna',
          payload: {
            'name': 'Luna',
            'archived': true,
            'householdId': hid,
          },
          writtenAt: DateTime.utc(2026, 12, 3),
          revision: 3,
        ),
      ],
    );
    final deleted = await files.delete(
      bearerToken: a['token'] as String,
      documentId: DocumentId('legacy'),
    );
    expect(deleted.status, 403);
  });

  test('[REQ-DOC-005] empty upload bytes return 400', () async {
    final a = await register('emptyb@muru.app');
    await seedPet(householdId: a['householdId'] as String);
    final up = await files.upload(
      bearerToken: a['token'] as String,
      documentId: DocumentId('empty-bytes'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: const [],
      archived: false,
    );
    expect(up.status, 400);
  });

  test('[REQ-DOC-007] upload pace survives handler restart', () async {
    final a = await register('pace@muru.app');
    await seedPet(householdId: a['householdId'] as String);
    files = HouseholdFileHandlers(
      auth: auth,
      catalog: store.planCatalog,
      objects: objects,
      heicConverter: FakeHeicConverter(jpegBytes: utf8.encode('jpeg-bytes')),
      metaStore: store.householdFiles,
      syncStore: store,
      paceMaxFiles: 1,
    );
    final first = await files.upload(
      bearerToken: a['token'] as String,
      documentId: DocumentId('pace-1'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: utf8.encode('%PDF-1'),
      archived: false,
    );
    expect(first.status, 200);
    final restarted = HouseholdFileHandlers(
      auth: auth,
      catalog: store.planCatalog,
      objects: objects,
      heicConverter: FakeHeicConverter(jpegBytes: utf8.encode('jpeg-bytes')),
      metaStore: store.householdFiles,
      syncStore: store,
      paceMaxFiles: 1,
    );
    final second = await restarted.upload(
      bearerToken: a['token'] as String,
      documentId: DocumentId('pace-2'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: utf8.encode('%PDF-2'),
      archived: false,
    );
    expect(second.status, 429);
  });

  test('[REQ-PLAN-002] household plan tier survives auth restart', () async {
    final dir = Directory.systemTemp.createTempSync('muru-auth-');
    addTearDown(() => dir.deleteSync(recursive: true));
    final path = '${dir.path}/auth.json';
    final first = HouseholdAuthMemory(persistPath: path);
    await first.loadPersisted();
    final session = await first.register(
      email: EmailAddress('tier@muru.app'),
      password: 'secret123',
    );
    expect(session, isNotNull);
    await first.assignPlanTier(session!.householdId, PlanTier.family);
    final second = HouseholdAuthMemory(persistPath: path);
    await second.loadPersisted();
    expect(second.planTierFor(session.householdId), PlanTier.family);
  });
}
