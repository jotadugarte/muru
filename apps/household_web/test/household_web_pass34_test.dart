import 'package:flutter_test/flutter_test.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_household_web/household_web_files.dart';
import 'package:muru_mobile/household_file_sync.dart';
import 'package:muru_mobile/production_heic_converter_stub.dart';

class _StoredJpegApi extends FakeHouseholdFileApi {
  static const jpeg = [0xFF, 0xD8, 0xFF, 0x01];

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
    if (mimeType != MimeType.heic) return;
    remote[id.value] = List<int>.from(jpeg);
    remoteMimes[id.value] = MimeType.jpeg;
  }
}

void main() {
  test('[REQ-DOC-006] web HEIC upload lists the stored JPEG size', () async {
    final api = _StoredJpegApi();
    final store = LocalDocumentStore(limit: StorageBytes(10 * 1024 * 1024));
    final client = HouseholdWebFileClient(
      api: api,
      upload: HouseholdDocumentUpload(
        maxFileSizeBytes: StorageBytes(10 * 1024 * 1024),
        heicConverter: ProductionHeicConverter(),
      ),
      documentStore: store,
    );
    final heic = <int>[0, 0, 0, 0, 0x66, 0x74, 0x79, 0x70, 1, 2, 3, 4, 5, 6];
    await client.add(
      id: DocumentId('heic-size'),
      petId: PetId('luna'),
      mimeType: MimeType.heic,
      bytes: heic,
    );
    expect(api.remote['heic-size'], _StoredJpegApi.jpeg);
    final listed = store.allLocalDocuments().singleWhere(
          (doc) => doc.id.value == 'heic-size',
        );
    expect(listed.size.value, _StoredJpegApi.jpeg.length);
    expect(listed.size.value, isNot(heic.length));
    expect(listed.mimeType, MimeType.jpeg);
  });
}
