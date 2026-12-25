import 'package:flutter_test/flutter_test.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_household_web/household_web_files.dart';
import 'package:muru_household_web/web_household_screen_files.dart';
import 'package:muru_mobile/household_file_sync.dart';

class _FailOnceDeleteApi extends FakeHouseholdFileApi {
  var failDelete = true;

  @override
  Future<void> delete(DocumentId id) async {
    if (failDelete) {
      failDelete = false;
      throw StateError('network');
    }
    await super.delete(id);
  }
}

void main() {
  test('[REQ-WEB-001] failed session lookup on web list refresh does not retry a queued delete',
      () async {
    final api = _FailOnceDeleteApi();
    final client = HouseholdWebFileClient(
      api: api,
      upload: HouseholdDocumentUpload(
        maxFileSizeBytes: StorageBytes(10 * 1024 * 1024),
        heicConverter: FakeHeicConverter(jpegBytes: const [1, 2, 3]),
      ),
    );
    await client.add(
      id: DocumentId('web-lookup-retry'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: const [1, 2, 3, 4],
      kind: LocalDocKind.petDocument,
    );
    await client.delete(DocumentId('web-lookup-retry'));
    expect(client.canRetry, isTrue);
    expect(api.remote.containsKey('web-lookup-retry'), isTrue);
    final files = WebHouseholdScreenFiles(
      client,
      beforeWrite: () async {
        throw StateError('session lookup failed');
      },
    );
    await files.refreshListed();
    expect(api.remote.containsKey('web-lookup-retry'), isTrue);
    expect(client.canRetry, isTrue);
  });
}
