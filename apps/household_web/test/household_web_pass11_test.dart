import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_household_web/household_web_files.dart';
import 'package:muru_mobile/http_household_file_api.dart';

void main() {
  test('[REQ-DOC-006] web HTTP 413 and 422 keep oversize and HEIC notices', () async {
    Future<String?> noticeFor(int status) async {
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
          heicConverter: FailingHeicConverter(),
        ),
      );
      await files.add(
        id: DocumentId('heic-web'),
        petId: PetId('luna'),
        mimeType: MimeType.heic,
        bytes: const [1, 2, 3, 4],
      );
      return files.error;
    }

    expect(await noticeFor(413), contains('File exceeds'));
    expect(await noticeFor(422), contains('HEIC'));
  });
}
