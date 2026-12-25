import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_mobile/household_file_sync.dart';
import 'package:muru_mobile/http_household_file_api.dart';

class _DownloadFailOnceApi extends FakeHouseholdFileApi {
  var failDownload = true;

  @override
  Future<List<int>> download(DocumentId id) async {
    if (failDownload) throw StateError('missing');
    return super.download(id);
  }
}

void main() {
  test('[REQ-DOC-006] phone HEIC over cap still uploads when JPG may fit', () async {
    final api = FakeHouseholdFileApi();
    final client = HouseholdFileMobileClient(
      api: api,
      store: LocalDocumentStore(limit: StorageBytes(10 * 1024 * 1024)),
      upload: HouseholdDocumentUpload(
        maxFileSizeBytes: StorageBytes(80),
        heicConverter: FailingHeicConverter(),
      ),
    );
    await client.add(
      id: DocumentId('heic-over'),
      petId: PetId('luna'),
      mimeType: MimeType.heic,
      bytes: List<int>.filled(200, 1),
      kind: LocalDocKind.petDocument,
    );
    expect(api.remote['heic-over'], isNotNull);
    expect(client.warning, isNot(contains('File exceeds')));
  });

  test('[REQ-DOC-006] phone HEIC fallback still lists after JPG download retry', () async {
    final api = _DownloadFailOnceApi();
    final store = LocalDocumentStore(limit: StorageBytes(10 * 1024 * 1024));
    final client = HouseholdFileMobileClient(
      api: api,
      store: store,
      upload: HouseholdDocumentUpload(
        maxFileSizeBytes: StorageBytes(10 * 1024 * 1024),
        heicConverter: FailingHeicConverter(),
      ),
    );
    await client.add(
      id: DocumentId('heic-retry'),
      petId: PetId('luna'),
      mimeType: MimeType.heic,
      bytes: const [1, 2, 3, 4],
      kind: LocalDocKind.petDocument,
    );
    api.failDownload = false;
    await client.refreshListed();
    expect(
      store.allLocalDocuments().any((d) => d.id.value == 'heic-retry'),
      isTrue,
    );
  });

  test('[REQ-DOC-006] HTTP 413 and 422 keep oversize and HEIC notices', () async {
    Future<String?> noticeFor(int status) async {
      final api = HttpHouseholdFileApi(
        baseUrl: 'https://example.test',
        authToken: 't',
        client: MockClient((request) async {
          return http.Response('{"error":"x"}', status);
        }),
      );
      final client = HouseholdFileMobileClient(
        api: api,
        store: LocalDocumentStore(limit: StorageBytes(10 * 1024 * 1024)),
        upload: HouseholdDocumentUpload(
          maxFileSizeBytes: StorageBytes(10 * 1024 * 1024),
          heicConverter: FailingHeicConverter(),
        ),
      );
      await client.add(
        id: DocumentId('heic-http'),
        petId: PetId('luna'),
        mimeType: MimeType.heic,
        bytes: const [1, 2, 3, 4],
        kind: LocalDocKind.petDocument,
      );
      return client.warning;
    }

    expect(await noticeFor(413), contains('File exceeds'));
    expect(await noticeFor(422), contains('HEIC'));
  });
}
