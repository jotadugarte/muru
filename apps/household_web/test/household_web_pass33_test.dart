import 'package:flutter_test/flutter_test.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_household_web/household_web_files.dart';
import 'package:muru_mobile/household_file_sync.dart';

void main() {
  test('[REQ-WEB-001] a later successful add does not drop a queued web delete', () async {
    final api = FakeHouseholdFileApi();
    final client = HouseholdWebFileClient(
      api: api,
      upload: HouseholdDocumentUpload(
        maxFileSizeBytes: StorageBytes(10 * 1024 * 1024),
        heicConverter: FakeHeicConverter(jpegBytes: const [1, 2, 3]),
      ),
    );
    await client.add(
      id: DocumentId('keep-del'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: const [1, 2, 3, 4],
      kind: LocalDocKind.petDocument,
    );
    api.failNextDelete = true;
    await client.delete(DocumentId('keep-del'));
    expect(api.remote.containsKey('keep-del'), isTrue);
    expect(client.canRetry, isTrue);
    await client.add(
      id: DocumentId('later-add'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: const [5, 6, 7, 8],
      kind: LocalDocKind.petDocument,
    );
    expect(api.remote.containsKey('later-add'), isTrue);
    await client.refreshListed();
    expect(api.remote.containsKey('keep-del'), isFalse);
    expect(api.remote.containsKey('later-add'), isTrue);
  });
}
