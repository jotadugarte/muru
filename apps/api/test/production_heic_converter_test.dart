import 'dart:io';

import 'package:muru_api/muru_api.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:postgres/postgres.dart';
import 'package:test/test.dart';

/// REQ-DOC-001 / REQ-DOC-006 — production HEIC conversion
void main() {
  test('[REQ-DOC-006] production converter turns a real HEIC into JPEG', () async {
    final heic = await File('test/fixtures/tiny.heic').readAsBytes();
    expect(heic, isNotEmpty);
    final jpeg = await ProductionHeicConverter().toJpeg(heic);
    expect(jpeg.length, greaterThan(3));
    expect(jpeg[0], 0xFF);
    expect(jpeg[1], 0xD8);
    expect(jpeg, isNot(equals(heic)));
  });

  test('[REQ-DOC-006] production converter rejects garbage as conversion failure', () async {
    expect(
      () => ProductionHeicConverter().toJpeg(const [1, 2, 3, 4]),
      throwsA(isA<HeicConversionFailedException>()),
    );
  });

  test('[REQ-DOC-006] household file route wires ProductionHeicConverter', () {
    final source = File('routes/household/files/index.dart').readAsStringSync();
    expect(source, contains('ProductionHeicConverter'));
    expect(source, isNot(contains('FailingHeicConverter')));
  });

  test('[REQ-DOC-006] API upload of a real HEIC stores JPEG', () async {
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
    final files = HouseholdFileHandlers(
      auth: auth,
      catalog: store.planCatalog,
      objects: MemoryObjectStore(),
      heicConverter: ProductionHeicConverter(),
      metaStore: store.householdFiles,
      syncStore: store,
    );
    final reg = await http.register(email: 'heic@muru.app', password: 'secret123');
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
    final heic = await File('test/fixtures/tiny.heic').readAsBytes();
    final up = await files.upload(
      bearerToken: reg.body['token'] as String,
      documentId: DocumentId('photo-heic'),
      petId: PetId('luna'),
      mimeType: MimeType.heic,
      bytes: heic,
      archived: false,
    );
    expect(up.status, 200);
    expect(up.body['mimeType'], 'jpeg');
    final down = await files.download(
      bearerToken: reg.body['token'] as String,
      documentId: DocumentId('photo-heic'),
    );
    expect(down.status, 200);
    expect(down.bytes, isNotNull);
    expect(down.bytes![0], 0xFF);
    expect(down.bytes![1], 0xD8);
    expect(down.bytes, isNot(equals(heic)));
  });
}
