import 'package:flutter_test/flutter_test.dart';
import 'package:muru_data/muru_data.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_mobile/household_file_sync.dart';
import 'package:muru_mobile/household_screen_files.dart';
import 'package:muru_mobile/primer_producto_flow.dart';

void main() {
  test('[REQ-DOC-005] saving a profile photo does not write a /photos/ sentinel', () async {
    final db = MuruDatabase.memory();
    addTearDown(db.close);
    final api = FakeHouseholdFileApi();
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
    final pet = await repo.getPetProfile(PetId('pet-pp'));
    expect(pet, isNotNull);
    expect(pet!.photo.path.startsWith('/photos/'), isFalse);
  });

  test('[REQ-SAL-003] saving a profile photo keeps the preferred weight unit', () async {
    final db = MuruDatabase.memory();
    addTearDown(db.close);
    final api = FakeHouseholdFileApi();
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
    final existing = await repo.getPetProfile(PetId('pet-pp'));
    await repo.upsertPetProfile(
      existing!.copyWith(preferredWeightUnit: WeightUnit.lb),
      writtenAt: DateTime.now().toUtc(),
    );
    await primer.saveProfilePhoto();
    final pet = await repo.getPetProfile(PetId('pet-pp'));
    expect(pet!.preferredWeightUnit, WeightUnit.lb);
  });
}
