import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_mobile/household_file_sync.dart';

void main() {
  test('[REQ-DOC-005] session pet push failure is not swallowed before a household file write',
      () {
    final src = File('lib/main.dart').readAsStringSync();
    final start = src.indexOf('Future<void> _pushSessionPets');
    final end = src.indexOf('Future<HouseholdFileMobileClient> _wireHouseholdFiles');
    expect(start, greaterThanOrEqualTo(0));
    expect(end, greaterThan(start));
    final body = src.substring(start, end);
    expect(body, contains('pushLocalPetsToRemote'));
    expect(body, isNot(contains('} catch')));
    expect(body, isNot(contains("error.message == 'session lookup failed'")));
  });

  test('[REQ-DOC-005] pending upload queue has a hard release bound', () async {
    final api = FakeHouseholdFileApi()..failNextUpload = true;
    final client = HouseholdFileMobileClient(
      api: api,
      store: LocalDocumentStore(limit: StorageBytes(10 * 1024 * 1024)),
      upload: HouseholdDocumentUpload(
        maxFileSizeBytes: StorageBytes(10 * 1024 * 1024),
        heicConverter: FakeHeicConverter(jpegBytes: const [1, 2, 3]),
      ),
    );
    client.online = false;
    const max = 10000;
    var n = 0;
    while (n < max + 2) {
      await client.add(
        id: DocumentId('q-$n'),
        petId: PetId('luna'),
        mimeType: MimeType.pdf,
        bytes: const [1, 2, 3, 4],
        kind: LocalDocKind.petDocument,
      );
      n++;
    }
    expect(client.pendingUploads.length, lessThanOrEqualTo(max));
  });
}
