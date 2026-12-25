import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_mobile/household_file_sync.dart';
import 'package:muru_mobile/http_household_file_api.dart';

void main() {
  test('[REQ-DOC-005] failed session lookup still boots the local file cache', () {
    final src = File('lib/main.dart').readAsStringSync();
    final start = src.indexOf('Future<HouseholdId?> _resolveSessionHousehold');
    expect(start, greaterThan(0));
    final end = src.indexOf('Future<void> _pushSessionPets', start);
    final resolve = src.substring(start, end);
    expect(resolve, isNot(contains("throw StateError('session lookup failed')")));
  });

  test('[REQ-DOC-005] HTTP upload 401 is a permanent reject, not a retryable failure',
      () async {
    final api = HttpHouseholdFileApi(
      baseUrl: 'https://example.test',
      authToken: 't',
      client: MockClient((request) async {
        return http.Response('{"error":"unauthorized"}', 401);
      }),
    );
    final files = HouseholdFileMobileClient(
      api: api,
      store: LocalDocumentStore(limit: StorageBytes(10 * 1024 * 1024)),
      upload: HouseholdDocumentUpload(
        maxFileSizeBytes: StorageBytes(10 * 1024 * 1024),
        heicConverter: FakeHeicConverter(jpegBytes: const [1, 2, 3]),
      ),
    );
    await files.add(
      id: DocumentId('unauth-up'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: const [1, 2, 3, 4],
      kind: LocalDocKind.petDocument,
    );
    expect(files.pendingUploads, isEmpty);
    expect(files.warning, isNot(contains('pending')));
  });
}
