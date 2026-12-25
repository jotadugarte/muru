import 'dart:convert';
import 'dart:io';

import 'package:muru_api/muru_api.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:postgres/postgres.dart';
import 'package:test/test.dart';

/// Pass-6 review: complete puts, household-scoped ids, session pets, plan cap.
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
    required String petId,
  }) {
    return store.push(
      rows: [
        SyncRow(
          entityType: 'pet',
          entityId: petId,
          payload: {
            'name': 'Luna',
            'archived': false,
            'householdId': householdId,
          },
          writtenAt: DateTime.utc(2026, 12, 1),
          revision: 1,
        ),
      ],
    );
  }

  test('[REQ-DOC-005] empty object file is not a finished store', () async {
    final dir = await Directory.systemTemp.createTemp('muru-objects-');
    addTearDown(() async {
      if (await dir.exists()) await dir.delete(recursive: true);
    });
    final objects = FileObjectStore(dir);
    final key = ObjectKey.forDocument(
      householdId: HouseholdId('h-empty'),
      documentId: DocumentId('d-empty'),
    );
    final file = File('${dir.path}/h-empty/d-empty');
    await file.parent.create(recursive: true);
    await file.create();
    expect(await objects.get(key), isNull);
    await objects.put(key, utf8.encode('cipher-bytes'));
    expect(await objects.get(key), utf8.encode('cipher-bytes'));
  });

  test('[REQ-DOC-005] other household DocumentId is missing, not forbidden', () async {
    final a = await register('scope-a@muru.app');
    final b = await register('scope-b@muru.app');
    await seedPet(householdId: a['householdId'] as String, petId: 'luna-a');
    final up = await files.upload(
      bearerToken: a['token'] as String,
      documentId: DocumentId('health-1'),
      petId: PetId('luna-a'),
      mimeType: MimeType.pdf,
      bytes: utf8.encode('%PDF-a'),
      archived: false,
    );
    expect(up.status, 200);
    final down = await files.download(
      bearerToken: b['token'] as String,
      documentId: DocumentId('health-1'),
    );
    expect(down.status, 404);
    final deleted = await files.delete(
      bearerToken: b['token'] as String,
      documentId: DocumentId('health-1'),
    );
    expect(deleted.status, 404);
  });

  test('[REQ-DOC-005] two households can keep the same pet id', () async {
    final a = await register('pet-a@muru.app');
    final b = await register('pet-b@muru.app');
    await seedPet(householdId: a['householdId'] as String, petId: 'pet-pp');
    await seedPet(householdId: b['householdId'] as String, petId: 'pet-pp');
    final first = await files.upload(
      bearerToken: a['token'] as String,
      documentId: DocumentId('doc-a'),
      petId: PetId('pet-pp'),
      mimeType: MimeType.pdf,
      bytes: utf8.encode('%PDF-a'),
      archived: false,
    );
    final second = await files.upload(
      bearerToken: b['token'] as String,
      documentId: DocumentId('doc-b'),
      petId: PetId('pet-pp'),
      mimeType: MimeType.pdf,
      bytes: utf8.encode('%PDF-b'),
      archived: false,
    );
    expect(first.status, 200);
    expect(second.status, 200);
    final downA = await files.download(
      bearerToken: a['token'] as String,
      documentId: DocumentId('doc-a'),
    );
    expect(downA.status, 200);
    expect(downA.bytes, utf8.encode('%PDF-a'));
  });

  test('[REQ-PLAN-002] session body includes the household plan tier', () async {
    final a = await register('plan@muru.app');
    expect(a['planTier'], 'free');
    final session = await auth.sessionForToken(a['token'] as String);
    await auth.assignPlanTier(session!.householdId, PlanTier.family);
    final login = await http.login(email: 'plan@muru.app', password: 'secret123');
    expect(login.status, 200);
    expect(login.body['planTier'], 'family');
  });

  test('[REQ-DOC-005] schema reference documents composite file metadata key', () {
    final src = File('../../docs/core/SCHEMA_REFERENCE.md').readAsStringSync();
    expect(src, contains('PRIMARY KEY `(household_id, document_id)`'));
    expect(src, contains('household_file_puts'));
    expect(src, contains('household_file_deletes'));
    expect(src, isNot(contains('household_file_meta(document_id PK')));
  });
}
