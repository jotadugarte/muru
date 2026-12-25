import 'dart:convert';
import 'dart:io';

import 'package:muru_api/muru_api.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:postgres/postgres.dart';
import 'package:test/test.dart';

/// REQ-DOC-005 / REQ-DOC-008 / REQ-ADMIN-002 / REQ-DOC-009
void main() {
  late HouseholdAuthMemory auth;
  late HouseholdHttpHandlers http;
  late SyncStore store;
  late HouseholdFileHandlers files;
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

  Future<void> seedPet(Map<String, Object?> account, {bool archived = false}) {
    return store.push(
      rows: [
        SyncRow(
          entityType: 'pet',
          entityId: 'luna',
          payload: {
            'name': 'Luna',
            'archived': archived,
            'householdId': account['householdId'],
          },
          writtenAt: DateTime.utc(2026, 12, 1),
          revision: 1,
        ),
      ],
    );
  }

  test('[REQ-DOC-005] _storeNew stays within the 60-line function limit', () {
    final src = File('lib/src/household_files.dart').readAsStringSync();
    final start = src.indexOf('Future<({int status, Map<String, Object?> body, List<int>? bytes})> _storeNew');
    expect(start, greaterThan(0));
    final brace = src.indexOf('{', start);
    var depth = 0;
    var end = brace;
    for (var i = brace; i < src.length; i++) {
      if (src[i] == '{') depth++;
      if (src[i] == '}') {
        depth--;
        if (depth == 0) {
          end = i;
          break;
        }
      }
    }
    final body = src.substring(start, end + 1);
    final lines = body.split('\n').length;
    expect(lines, lessThanOrEqualTo(60));
  });

  test('[REQ-DOC-005] HTTPS session required; missing session denied', () async {
    final denied = await files.upload(
      bearerToken: null,
      documentId: DocumentId('d1'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: utf8.encode('%PDF'),
      archived: false,
    );
    expect(denied.status, 401);
  });

  test('[REQ-ADMIN-002] member of another household denied; admin cannot download', () async {
    final a = await register('maria@muru.app');
    final b = await register('otra@muru.app');
    await seedPet(a);
    final up = await files.upload(
      bearerToken: a['token'] as String,
      documentId: DocumentId('d1'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: utf8.encode('%PDF-1'),
      archived: false,
    );
    expect(up.status, 200);
    final other = await files.download(
      bearerToken: b['token'] as String,
      documentId: DocumentId('d1'),
    );
    expect(other.status, 404);
    await store.adminAuth.createAdmin(
      id: AdminUserId('adm-files'),
      email: EmailAddress('ops-files@muru.test'),
      password: 'admin-secret',
    );
    final admin = await store.adminAuth.login(
      email: EmailAddress('ops-files@muru.test'),
      password: 'admin-secret',
    );
    final adminDl = await files.download(
      bearerToken: admin!.token,
      documentId: DocumentId('d1'),
    );
    expect(adminDl.status, anyOf(401, 403));
  });

  test('[REQ-DOC-008] upload encrypts then stores; download decrypts for the member', () async {
    final a = await register('maria@muru.app');
    await seedPet(a);
    final plain = utf8.encode('%PDF-hello');
    final up = await files.upload(
      bearerToken: a['token'] as String,
      documentId: DocumentId('d1'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: plain,
      archived: false,
    );
    expect(up.status, 200);
    final hid = a['householdId'] as String;
    final stored = await objects.get(
      ObjectKey.forDocument(
        householdId: HouseholdId(hid),
        documentId: DocumentId('d1'),
      ),
    );
    expect(stored, isNotNull);
    expect(stored, isNot(equals(plain)));
    final dl = await files.download(
      bearerToken: a['token'] as String,
      documentId: DocumentId('d1'),
    );
    expect(dl.status, 200);
    expect(dl.bytes, plain);
  });

  test('[REQ-DOC-005] delete removes the object', () async {
    final a = await register('maria@muru.app');
    await seedPet(a);
    await files.upload(
      bearerToken: a['token'] as String,
      documentId: DocumentId('d1'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: utf8.encode('%PDF-hello'),
      archived: false,
    );
    final del = await files.delete(
      bearerToken: a['token'] as String,
      documentId: DocumentId('d1'),
    );
    expect(del.status, 200);
    final dl = await files.download(
      bearerToken: a['token'] as String,
      documentId: DocumentId('d1'),
    );
    expect(dl.status, 404);
  });

  test('[REQ-DOC-009] removed member denied; new member can download existing files', () async {
    final owner = await register('owner@muru.app');
    await seedPet(owner);
    await files.upload(
      bearerToken: owner['token'] as String,
      documentId: DocumentId('d1'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: utf8.encode('%PDF-hello'),
      archived: false,
    );
    final issued = await http.issueInvite(
      authorization: 'Bearer ${owner['token']}',
      inviteeContact: 'pedro@muru.app',
    );
    expect(issued.status, 200);
    final magic = auth.inviteLinksSent.last.split('token=').last;
    final pedro = await http.acceptInvite(
      code: magic,
      email: 'pedro@muru.app',
      password: 'invitee99',
    );
    expect(pedro.status, 200);
    final seen = await files.download(
      bearerToken: pedro.body['token'] as String,
      documentId: DocumentId('d1'),
    );
    expect(seen.status, 200);
    await auth.detachMember(email: EmailAddress('pedro@muru.app'));
    final gone = await files.download(
      bearerToken: pedro.body['token'] as String,
      documentId: DocumentId('d1'),
    );
    expect(gone.status, anyOf(401, 403));
  });

  test('[REQ-DOC-007] oversize wrong type HEIC-fail and pace return clear errors', () async {
    final a = await register('maria@muru.app');
    await seedPet(a);
    final token = a['token'] as String;
    final oversize = await files.upload(
      bearerToken: token,
      documentId: DocumentId('big'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: List<int>.filled(10 * 1024 * 1024 + 1, 1),
      archived: false,
    );
    expect(oversize.status, 413);
    expect(oversize.body['error'], 'file_too_large');

    expect(
      () => MimeType.fromWire('gif'),
      throwsA(isA<UnsupportedDocumentTypeException>()),
    );

    files = HouseholdFileHandlers(
      auth: auth,
      catalog: store.planCatalog,
      objects: objects,
      heicConverter: FailingHeicConverter(),
      metaStore: store.householdFiles,
      syncStore: store,
    );
    final heicFail = await files.upload(
      bearerToken: token,
      documentId: DocumentId('heic'),
      petId: PetId('luna'),
      mimeType: MimeType.heic,
      bytes: const [1, 2, 3, 4],
      archived: false,
    );
    expect(heicFail.status, 422);
    expect(heicFail.body['error'], 'heic_conversion_failed');

    files = HouseholdFileHandlers(
      auth: auth,
      catalog: store.planCatalog,
      objects: objects,
      heicConverter: FakeHeicConverter(jpegBytes: utf8.encode('jpeg-bytes')),
      paceMaxFiles: 1,
      metaStore: store.householdFiles,
      syncStore: store,
    );
    final first = await files.upload(
      bearerToken: token,
      documentId: DocumentId('p1'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: utf8.encode('%PDF-a'),
      archived: false,
    );
    expect(first.status, 200);
    final paced = await files.upload(
      bearerToken: token,
      documentId: DocumentId('p2'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: utf8.encode('%PDF-b'),
      archived: false,
    );
    expect(paced.status, 429);
    expect(paced.body['error'], 'upload_pace');
  });

  test('[REQ-DOC-005] archived pet rejects upload; first DocumentId wins', () async {
    final a = await register('maria@muru.app');
    final token = a['token'] as String;
    await store.push(
      rows: [
        SyncRow(
          entityType: 'pet',
          entityId: 'luna',
          payload: {
            'name': 'Luna',
            'archived': true,
            'householdId': a['householdId'],
          },
          writtenAt: DateTime.utc(2026, 12, 1),
          revision: 1,
        ),
      ],
    );
    final archived = await files.upload(
      bearerToken: token,
      documentId: DocumentId('arch'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: utf8.encode('%PDF-a'),
      archived: false,
    );
    expect(archived.status, 403);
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
          writtenAt: DateTime.utc(2026, 12, 2),
          revision: 2,
        ),
      ],
    );
    final first = await files.upload(
      bearerToken: token,
      documentId: DocumentId('same'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: utf8.encode('%PDF-first'),
      archived: false,
    );
    expect(first.status, 200);
    final second = await files.upload(
      bearerToken: token,
      documentId: DocumentId('same'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: utf8.encode('%PDF-second'),
      archived: false,
    );
    expect(second.status, 200);
    final dl = await files.download(bearerToken: token, documentId: DocumentId('same'));
    expect(dl.bytes, utf8.encode('%PDF-first'));
  });

  test('[REQ-DOC-008] file metadata and household key persist in Postgres; bytes stay in the store',
      () async {
    final a = await register('persist@muru.app');
    await seedPet(a);
    final token = a['token'] as String;
    final up = await files.upload(
      bearerToken: token,
      documentId: DocumentId('keep'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: utf8.encode('%PDF-keep'),
      archived: false,
    );
    expect(up.status, 200);

    final restarted = HouseholdFileHandlers(
      auth: auth,
      catalog: store.planCatalog,
      objects: objects,
      heicConverter: FakeHeicConverter(jpegBytes: utf8.encode('jpeg-bytes')),
      metaStore: store.householdFiles,
    );
    final dl = await restarted.download(
      bearerToken: token,
      documentId: DocumentId('keep'),
    );
    expect(dl.status, 200);
    expect(dl.bytes, utf8.encode('%PDF-keep'));

    final keyRows = await store.debugQuery(
      "SELECT household_id FROM household_file_keys",
    );
    expect(keyRows, isNotEmpty);
    final metaRows = await store.debugQuery(
      "SELECT document_id FROM household_file_meta WHERE document_id = 'keep'",
    );
    expect(metaRows, isNotEmpty);
    final blob = await store.debugQuery(
      "SELECT column_name FROM information_schema.columns "
      "WHERE table_name = 'household_file_meta'",
    );
    final names = blob.map((r) => '${r[0]}').toList();
    expect(names, isNot(contains('bytes')));
    expect(names, isNot(contains('ciphertext')));
  });

  test('[REQ-DOC-005] archived pet rejects upload even if the client omits archived', () async {
    final a = await register('arch-omit@muru.app');
    final token = a['token'] as String;
    await store.push(
      rows: [
        SyncRow(
          entityType: 'pet',
          entityId: 'luna',
          payload: {
            'name': 'Luna',
            'archived': true,
            'householdId': a['householdId'],
          },
          writtenAt: DateTime.utc(2026, 12, 1),
          revision: 1,
        ),
      ],
    );
    final archived = await files.upload(
      bearerToken: token,
      documentId: DocumentId('arch-omit'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: utf8.encode('%PDF-a'),
      archived: false,
    );
    expect(archived.status, 403);
    expect(archived.body['error'], 'archived_pet');
    expect(await objects.get(
      ObjectKey.forDocument(
        householdId: HouseholdId(a['householdId'] as String),
        documentId: DocumentId('arch-omit'),
      ),
    ), isNull);
  });

  test('[REQ-DOC-005] archived pet rejects delete', () async {
    final a = await register('arch-del@muru.app');
    await seedPet(a);
    final token = a['token'] as String;
    final up = await files.upload(
      bearerToken: token,
      documentId: DocumentId('keep-arch'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: utf8.encode('%PDF-keep'),
      archived: false,
    );
    expect(up.status, 200);
    await store.push(
      rows: [
        SyncRow(
          entityType: 'pet',
          entityId: 'luna',
          payload: {
            'name': 'Luna',
            'archived': true,
            'householdId': a['householdId'],
          },
          writtenAt: DateTime.utc(2026, 12, 2),
          revision: 1,
        ),
      ],
    );
    final deleted = await files.delete(
      bearerToken: token,
      documentId: DocumentId('keep-arch'),
    );
    expect(deleted.status, 403);
    final dl = await files.download(
      bearerToken: token,
      documentId: DocumentId('keep-arch'),
    );
    expect(dl.status, 200);
  });

  test('[REQ-DOC-005] empty documentId or petId cannot be constructed', () {
    expect(() => DocumentId(''), throwsArgumentError);
    expect(() => PetId('  '), throwsArgumentError);
  });

  test('[REQ-DOC-005] member lists household files uploaded earlier', () async {
    final a = await register('list@muru.app');
    await seedPet(a);
    final token = a['token'] as String;
    final up = await files.upload(
      bearerToken: token,
      documentId: DocumentId('listed-1'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: utf8.encode('%PDF-list'),
      archived: false,
    );
    expect(up.status, 200);
    final listed = await files.list(bearerToken: token);
    expect(listed.status, 200);
    final rows = listed.body['files'] as List<Object?>;
    expect(rows, isNotEmpty);
    expect(
      rows.any((row) => (row as Map)['documentId'] == 'listed-1'),
      isTrue,
    );
  });

  test('[REQ-DOC-007] family household uses the family file cap, not free', () async {
    final a = await register('family-cap@muru.app');
    await seedPet(a);
    final token = a['token'] as String;
    await auth.assignPlanTier(
      HouseholdId(a['householdId'] as String),
      PlanTier.family,
    );
    await store.planCatalog.updateTier(
      id: 'family',
      maxSeats: 6,
      maxLocalDocumentBytes: 5 * 1024 * 1024,
      maxPets: 8,
      maxFileSizeBytes: 40,
      uploadPaceFiles: 20,
      uploadPaceWindowMinutes: 10,
      features: const {'ai': false, 'plusPermissions': false},
      updatedBy: 'adm',
    );
    final over = await files.upload(
      bearerToken: token,
      documentId: DocumentId('fam-over'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: List<int>.filled(41, 1),
      archived: false,
    );
    expect(over.status, 413);
  });
}
