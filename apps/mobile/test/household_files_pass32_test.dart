import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:muru_data/muru_data.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_mobile/household_file_sync.dart';
import 'package:muru_mobile/household_screen_files.dart';
import 'package:muru_mobile/primer_producto_flow.dart';

class _RejectDeleteUntilOkApi extends FakeHouseholdFileApi {
  var rejectDelete = true;

  @override
  Future<void> delete(DocumentId id) async {
    if (rejectDelete) {
      throw HouseholdFileRejectedException('forbidden');
    }
    await super.delete(id);
  }
}

void main() {
  test('[REQ-DOC-005] failed session lookup on list refresh does not flush a pending delete',
      () async {
    final api = FakeHouseholdFileApi();
    final store = LocalDocumentStore(limit: StorageBytes(10 * 1024 * 1024));
    final client = HouseholdFileMobileClient(
      api: api,
      store: store,
      upload: HouseholdDocumentUpload(
        maxFileSizeBytes: StorageBytes(10 * 1024 * 1024),
        heicConverter: FakeHeicConverter(jpegBytes: const [1, 2, 3]),
      ),
    );
    await client.add(
      id: DocumentId('lookup-flush'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: const [1, 2, 3, 4],
      kind: LocalDocKind.petDocument,
    );
    client.online = false;
    await client.delete(DocumentId('lookup-flush'));
    client.online = true;
    final files = MobileHouseholdScreenFiles(
      client,
      beforeWrite: () async {
        throw StateError('session lookup failed');
      },
    );
    await files.refreshListed();
    expect(api.remote.containsKey('lookup-flush'), isTrue);
    expect(client.pendingDeletes, contains('lookup-flush'));
  });

  test('[REQ-DOC-005] boot skips pending household writes after a failed session lookup', () {
    final src = File('lib/main.dart').readAsStringSync();
    final start = src.indexOf('Future<HouseholdFileMobileClient> _wireHouseholdFiles');
    expect(start, greaterThan(0));
    final body = src.substring(start, src.indexOf('class MuruRootHome', start));
    expect(body, contains('flushWrites = false'));
    expect(body, isNot(contains('} catch (_) {}\n  try {\n    await fileClient.flushPending();')));
  });

  test('[REQ-DOC-005] Documents refresh uses the household session write gate', () {
    final src = File('lib/document_backup_export_flow.dart').readAsStringSync();
    expect(src, contains('householdFiles'));
    expect(src, contains('refreshListed'));
    expect(
      src,
      isNot(contains('householdZip?.files.flushPending()')),
    );
  });

  test('[REQ-DOC-005] a failed previous-photo delete keeps the pending profile replace',
      () async {
    final db = MuruDatabase.memory();
    addTearDown(db.close);
    final api = _RejectDeleteUntilOkApi();
    final store = LocalDocumentStore(limit: StorageBytes(10 * 1024 * 1024));
    final files = HouseholdFileMobileClient(
      api: api,
      store: store,
      upload: HouseholdDocumentUpload(
        maxFileSizeBytes: StorageBytes(10 * 1024 * 1024),
        heicConverter: FakeHeicConverter(jpegBytes: const [1, 2, 3]),
      ),
    );
    final primer = PrimerProductoController(
      repo: CimientosRepository(db),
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
    final firstId = api.remote.keys.single;
    await primer.saveProfilePhoto();
    expect(api.remote.containsKey(firstId), isTrue);
    expect(api.remote, hasLength(2));
    api.rejectDelete = false;
    await primer.completePendingPhotoReplace();
    expect(api.remote.containsKey(firstId), isFalse);
    expect(api.remote, hasLength(1));
  });
}
