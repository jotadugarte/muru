import 'dart:convert';

import 'package:muru_api/muru_api.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:postgres/postgres.dart';
import 'package:test/test.dart';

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

  test('[REQ-DOC-005] confirmed delete after store does not leave upload success on a gone file',
      () async {
    const rounds = 40;
    var bothOkGone = 0;
    for (var i = 0; i < rounds; i++) {
      await store.resetForTests();
      final again = await register('post-store-delete-$i@muru.app');
      await seedPet(again);
      final roundToken = again['token'] as String;
      final hid = HouseholdId(again['householdId'] as String);
      final id = DocumentId('post-$i');
      var uploadDone = false;
      final upload = files
          .upload(
            bearerToken: roundToken,
            documentId: id,
            petId: PetId('luna'),
            mimeType: MimeType.pdf,
            bytes: utf8.encode('%PDF-$i'),
            archived: false,
          )
          .whenComplete(() => uploadDone = true);
      const maxWait = 200;
      var waited = 0;
      while (!uploadDone && waited < maxWait) {
        final sealed = await objects.get(
          ObjectKey.forDocument(householdId: hid, documentId: id),
        );
        if (sealed != null) break;
        waited++;
        await Future<void>.delayed(const Duration(milliseconds: 1));
      }
      if (uploadDone) {
        await upload;
        continue;
      }
      var uploadReturned = false;
      var deleteReturned = false;
      final deletedFuture = files
          .delete(bearerToken: roundToken, documentId: id)
          .whenComplete(() => deleteReturned = true);
      final stored = await upload.whenComplete(() => uploadReturned = true);
      final deleteWonFirst = deleteReturned && !uploadReturned;
      final deleted = await deletedFuture;
      final down = await files.download(
        bearerToken: roundToken,
        documentId: id,
      );
      if (deleteWonFirst &&
          stored.status == 200 &&
          deleted.status == 200 &&
          down.status == 404) {
        bothOkGone++;
      }
    }
    expect(bothOkGone, 0);
  });
}
