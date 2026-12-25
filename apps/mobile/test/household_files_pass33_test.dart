import 'package:flutter_test/flutter_test.dart';
import 'package:muru_data/muru_data.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_mobile/household_file_sync.dart';
import 'package:muru_mobile/household_screen_files.dart';
import 'package:muru_mobile/primer_producto_flow.dart';

class _FailThenRejectDeleteApi extends FakeHouseholdFileApi {
  var deletes = 0;

  @override
  Future<void> delete(DocumentId id) async {
    deletes++;
    if (deletes == 1) throw StateError('delete_failed');
    throw HouseholdFileRejectedException('forbidden');
  }
}

void main() {
  test('[REQ-DOC-005] a pending previous-photo delete keeps metadata until it lands',
      () async {
    final db = MuruDatabase.memory();
    addTearDown(db.close);
    final api = _FailThenRejectDeleteApi();
    final store = LocalDocumentStore(limit: StorageBytes(10 * 1024 * 1024));
    final files = HouseholdFileMobileClient(
      api: api,
      store: store,
      upload: HouseholdDocumentUpload(
        maxFileSizeBytes: StorageBytes(10 * 1024 * 1024),
        heicConverter: FakeHeicConverter(jpegBytes: const [1, 2, 3]),
      ),
    );
    final repo = CimientosRepository(db);
    final primer = PrimerProductoController(
      repo: repo,
      calendarPush: ExternalCalendarPushService(
        google: InMemoryExternalCalendar(ExternalCalendarProvider.google),
        apple: InMemoryExternalCalendar(ExternalCalendarProvider.apple),
      ),
      documentStore: store,
      householdFiles: MobileHouseholdScreenFiles(files),
    );
    await primer.saveFullProfile(name: 'Luna', species: 'cat');
    await primer.saveProfilePhoto();
    expect(api.remote, hasLength(1));
    final firstId = DocumentId(api.remote.keys.single);
    await primer.saveProfilePhoto();
    expect(api.remote.containsKey(firstId.value), isTrue);
    final meta = await repo.documentsFor(PetId('pet-pp'));
    expect(meta.any((d) => d.id == firstId), isTrue);
    await files.flushPending();
    expect(files.localBytes(firstId), isNotNull);
    final restored = await repo.documentsFor(PetId('pet-pp'));
    expect(restored.any((d) => d.id == firstId), isTrue);
  });
}
