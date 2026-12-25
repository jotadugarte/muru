import 'package:flutter_test/flutter_test.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_household_web/household_web_files.dart';
import 'package:muru_mobile/household_file_sync.dart';
import 'package:muru_mobile/production_heic_converter_stub.dart';

class _StoredJpegListFailApi extends FakeHouseholdFileApi {
  static const jpeg = [0xFF, 0xD8, 0xFF, 0x01];
  var failList = false;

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

  @override
  Future<List<HouseholdFileListing>> list() async {
    if (failList) throw StateError('list failed');
    return super.list();
  }
}

void main() {
  test('[REQ-DOC-006] web HEIC size uses the stored JPEG when list fails', () async {
    final api = _StoredJpegListFailApi()..failList = true;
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
      id: DocumentId('heic-list-fail'),
      petId: PetId('luna'),
      mimeType: MimeType.heic,
      bytes: heic,
    );
    expect(api.remote['heic-list-fail'], _StoredJpegListFailApi.jpeg);
    final listed = store.allLocalDocuments().singleWhere(
          (doc) => doc.id.value == 'heic-list-fail',
        );
    expect(listed.size.value, _StoredJpegListFailApi.jpeg.length);
    expect(listed.size.value, isNot(heic.length));
  });
}
