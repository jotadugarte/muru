import 'dart:convert';
import 'dart:io';

import 'package:muru_api/muru_api.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:postgres/postgres.dart';
import 'package:test/test.dart';

/// Pass-8 review: published leftovers, session persist, decrypt, auth-before-body.
void main() {
  test('[REQ-DOC-005] published object stays readable if putting sidecar remains', () async {
    final dir = await Directory.systemTemp.createTemp('muru-objects-');
    addTearDown(() async {
      if (await dir.exists()) await dir.delete(recursive: true);
    });
    final objects = FileObjectStore(dir);
    final key = ObjectKey.forDocument(
      householdId: HouseholdId('h-done'),
      documentId: DocumentId('d-done'),
    );
    final bytes = utf8.encode('full-cipher-bytes');
    await objects.put(key, bytes);
    final dest = File('${dir.path}/h-done/d-done');
    await File('${dest.path}.putting').writeAsString('${bytes.length}');
    expect(await objects.get(key), bytes);
  });

  test('[REQ-AUTH-002] household session survives auth restart', () async {
    final dir = Directory.systemTemp.createTempSync('muru-auth-');
    addTearDown(() => dir.deleteSync(recursive: true));
    final path = '${dir.path}/auth.json';
    final first = HouseholdAuthMemory(persistPath: path);
    await first.loadPersisted();
    final session = await first.register(
      email: EmailAddress('session@muru.app'),
      password: 'secret123',
    );
    expect(session, isNotNull);
    final second = HouseholdAuthMemory(persistPath: path);
    await second.loadPersisted();
    final restored = await second.sessionForToken(session!.token);
    expect(restored, isNotNull);
    expect(restored!.householdId, session.householdId);
  });

  test('[REQ-DOC-005] download of undecryptable bytes is not a server error', () async {
    final auth = HouseholdAuthMemory();
    final http = HouseholdHttpHandlers(auth);
    final store = await SyncStore.connect(
      endpoint: 'localhost',
      port: 5432,
      database: 'muru_test',
      username: 'muru',
      password: 'muru',
      sslMode: SslMode.disable,
    );
    addTearDown(store.close);
    await store.resetForTests();
    final objects = MemoryObjectStore();
    final files = HouseholdFileHandlers(
      auth: auth,
      catalog: store.planCatalog,
      objects: objects,
      heicConverter: FakeHeicConverter(jpegBytes: utf8.encode('jpeg-bytes')),
      metaStore: store.householdFiles,
      syncStore: store,
    );
    final reg = await http.register(email: 'badcipher@muru.app', password: 'secret123');
    expect(reg.status, 200);
    final householdId = reg.body['householdId'] as String;
    await store.push(
      rows: [
        SyncRow(
          entityType: 'pet',
          entityId: 'luna',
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
    final up = await files.upload(
      bearerToken: reg.body['token'] as String,
      documentId: DocumentId('health-bad'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: utf8.encode('%PDF-x'),
      archived: false,
    );
    expect(up.status, 200);
    final badKey = ObjectKey.forDocument(
      householdId: HouseholdId(householdId),
      documentId: DocumentId('health-bad'),
    );
    await objects.delete(badKey);
    await objects.put(badKey, utf8.encode('not-ciphertext'));
    final down = await files.download(
      bearerToken: reg.body['token'] as String,
      documentId: DocumentId('health-bad'),
    );
    expect(down.status, isNot(500));
    expect(down.status, anyOf(404, 422));
  });

  test('[REQ-DOC-005] upload route checks the session before reading the body', () {
    final src = File('routes/household/files/index.dart').readAsStringSync();
    final sessionAt = src.indexOf('sessionForToken');
    final bodyAt = src.indexOf('request.body()');
    expect(sessionAt, greaterThan(-1));
    expect(bodyAt, greaterThan(sessionAt));
  });
}
