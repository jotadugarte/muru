import 'package:flutter_test/flutter_test.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_household_web/household_web_files.dart';
import 'package:muru_mobile/household_file_sync.dart';

class _JpegConverter implements HeicConverter {
  @override
  Future<List<int>> toJpeg(List<int> heicBytes) async =>
      const [0xFF, 0xD8, 0xFF, 0x01];
}

class _StoreThenThrowApi extends FakeHouseholdFileApi {
  @override
  Future<void> upload({
    required DocumentId id,
    required List<int> bytes,
    required MimeType mimeType,
    PetId? petId,
    LocalDocKind kind = LocalDocKind.petDocument,
    bool retry = false,
  }) async {
    await super.upload(
      id: id,
      bytes: bytes,
      mimeType: mimeType,
      petId: petId,
      kind: kind,
      retry: retry,
    );
    throw StateError('upload response lost');
  }
}

void main() {
  test('[REQ-DOC-006] converted HEIC whose upload response is lost lists the stored JPEG',
      () async {
    final api = _StoreThenThrowApi();
    final store = LocalDocumentStore(limit: StorageBytes(10 * 1024 * 1024));
    final client = HouseholdWebFileClient(
      api: api,
      upload: HouseholdDocumentUpload(
        maxFileSizeBytes: StorageBytes(10 * 1024 * 1024),
        heicConverter: _JpegConverter(),
      ),
      documentStore: store,
    );
    final heic = <int>[0, 0, 0, 0, 0x66, 0x74, 0x79, 0x70, 1, 2, 3, 4, 5, 6];
    await client.add(
      id: DocumentId('heic-catch'),
      petId: PetId('luna'),
      mimeType: MimeType.heic,
      bytes: heic,
    );
    expect(client.error, isNull);
    expect(api.remote.containsKey('heic-catch'), isTrue);
    final listed = store.allLocalDocuments().singleWhere(
          (doc) => doc.id.value == 'heic-catch',
        );
    expect(listed.mimeType, MimeType.jpeg);
    expect(listed.size.value, api.remote['heic-catch']!.length);
    expect(listed.size.value, isNot(heic.length));
  });
}
