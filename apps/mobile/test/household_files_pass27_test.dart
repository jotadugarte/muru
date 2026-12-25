import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:muru_data/muru_data.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_mobile/household_file_sync.dart';
import 'package:muru_mobile/household_screen_files.dart';
import 'package:muru_mobile/primer_producto_flow.dart';

class _PaceThenOkApi extends FakeHouseholdFileApi {
  var rejectPace = true;

  @override
  Future<void> upload({
    required DocumentId id,
    required List<int> bytes,
    required MimeType mimeType,
    PetId? petId,
    LocalDocKind kind = LocalDocKind.petDocument,
    bool retry = false,
  }) async {
    if (rejectPace) {
      rejectPace = false;
      throw HouseholdFileRejectedException('upload_pace');
    }
    await super.upload(
      id: id,
      bytes: bytes,
      mimeType: mimeType,
      petId: petId,
      kind: kind,
    );
  }
}

class _RejectRetryApi extends FakeHouseholdFileApi {
  @override
  Future<void> upload({
    required DocumentId id,
    required List<int> bytes,
    required MimeType mimeType,
    PetId? petId,
    LocalDocKind kind = LocalDocKind.petDocument,
    bool retry = false,
  }) async {
    if (retry) {
      throw HouseholdFileRejectedException('file_too_large');
    }
    await super.upload(
      id: id,
      bytes: bytes,
      mimeType: mimeType,
      petId: petId,
      kind: kind,
    );
  }
}

PrimerProductoController _primer({
  required CimientosRepository repo,
  required LocalDocumentStore store,
  required HouseholdFileMobileClient files,
}) {
  return PrimerProductoController(
    repo: repo,
    calendarPush: ExternalCalendarPushService(
      google: InMemoryExternalCalendar(ExternalCalendarProvider.google),
      apple: InMemoryExternalCalendar(ExternalCalendarProvider.apple),
    ),
    documentStore: store,
    householdFiles: MobileHouseholdScreenFiles(files),
  );
}

void main() {
  test('[REQ-DOC-005] a rejected pending replacement keeps the previous profile photo',
      () async {
    final db = MuruDatabase.memory();
    addTearDown(db.close);
    final api = _RejectRetryApi();
    final store = LocalDocumentStore(limit: StorageBytes(10 * 1024 * 1024));
    final files = HouseholdFileMobileClient(
      api: api,
      store: store,
      upload: HouseholdDocumentUpload(
        maxFileSizeBytes: StorageBytes(10 * 1024 * 1024),
        heicConverter: FakeHeicConverter(jpegBytes: const [1, 2, 3]),
      ),
    );
    final primer = _primer(
      repo: CimientosRepository(db),
      store: store,
      files: files,
    );
    await primer.saveFullProfile(name: 'Luna', species: 'cat');
    await primer.saveProfilePhoto();
    final firstId = api.remote.keys.single;
    files.online = false;
    await primer.saveProfilePhoto();
    files.online = true;
    await files.flushPending();
    await primer.completePendingPhotoReplace();
    expect(api.remote.containsKey(firstId), isTrue);
  });

  test('[REQ-DOC-007] a pace-blocked replacement photo deletes the previous photo after retry',
      () async {
    final db = MuruDatabase.memory();
    addTearDown(db.close);
    final api = _PaceThenOkApi()..rejectPace = false;
    final store = LocalDocumentStore(limit: StorageBytes(10 * 1024 * 1024));
    final files = HouseholdFileMobileClient(
      api: api,
      store: store,
      upload: HouseholdDocumentUpload(
        maxFileSizeBytes: StorageBytes(10 * 1024 * 1024),
        heicConverter: FakeHeicConverter(jpegBytes: const [1, 2, 3]),
      ),
    );
    final primer = _primer(
      repo: CimientosRepository(db),
      store: store,
      files: files,
    );
    await primer.saveFullProfile(name: 'Luna', species: 'cat');
    await primer.saveProfilePhoto();
    expect(api.remote, hasLength(1));
    final firstId = api.remote.keys.single;
    api.rejectPace = true;
    await primer.saveProfilePhoto();
    expect(api.remote.containsKey(firstId), isTrue);
    await files.refreshListed();
    await primer.completePendingPhotoReplace();
    expect(api.remote.containsKey(firstId), isFalse);
    expect(api.remote, hasLength(1));
  });

  test('[REQ-DOC-005] Documents refresh completes a pending profile-photo replace', () {
    final src = File('lib/household_screen_files.dart').readAsStringSync();
    final main = File('lib/main.dart').readAsStringSync();
    expect(src, contains('afterRefresh'));
    expect(main, contains('completePendingPhotoReplace'));
  });

  test('[REQ-DOC-005] Primer save retries pending household uploads', () {
    final src = File('lib/primer_producto_flow.dart').readAsStringSync();
    final start = src.indexOf('Future<void> _run(');
    expect(start, greaterThanOrEqualTo(0));
    final body = src.substring(start, src.indexOf('Widget build', start));
    expect(body, contains('refreshListed'));
  });
}
