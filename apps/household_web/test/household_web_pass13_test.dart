import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_household_web/household_web_files.dart';
import 'package:muru_mobile/http_household_file_api.dart';

void main() {
  test('[REQ-WEB-001] web HTTP 401 and 403 delete are permanent rejects', () async {
    Future<HouseholdWebFileClient> clientFor(int status) async {
      final api = HttpHouseholdFileApi(
        baseUrl: 'https://example.test',
        authToken: 't',
        client: MockClient((request) async {
          return http.Response('{"error":"x"}', status);
        }),
      );
      final files = HouseholdWebFileClient(
        api: api,
        upload: HouseholdDocumentUpload(
          maxFileSizeBytes: StorageBytes(10 * 1024 * 1024),
          heicConverter: FakeHeicConverter(jpegBytes: const [1, 2, 3]),
        ),
      );
      files.rememberListed(DocumentId('web-del'), PetId('luna'));
      await files.delete(DocumentId('web-del'));
      return files;
    }

    final unauthorized = await clientFor(401);
    expect(unauthorized.error, contains('rejected'));
    expect(unauthorized.canRetry, isFalse);

    final forbidden = await clientFor(403);
    expect(forbidden.error, contains('rejected'));
    expect(forbidden.canRetry, isFalse);
  });
}
