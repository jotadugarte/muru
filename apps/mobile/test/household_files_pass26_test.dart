import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:muru_data/muru_data.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_mobile/household_file_sync.dart';
import 'package:muru_mobile/household_screen_files.dart';
import 'package:muru_mobile/primer_producto_flow.dart';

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

int _quickSaveComplexity() {
  final src = File('lib/incidents_flow.dart').readAsStringSync();
  final start = src.indexOf('Future<void> quickSave');
  expect(start, greaterThanOrEqualTo(0));
  final brace = src.indexOf('{', start);
  var depth = 0;
  var end = brace;
  for (var i = brace; i < src.length; i++) {
    if (src[i] == '{') depth++;
    if (src[i] == '}') {
      depth--;
      if (depth == 0) {
        end = i;
        break;
      }
    }
  }
  final body = src.substring(brace, end + 1);
  var score = 1;
  for (final token in ['if (', 'if(', 'for (', 'for(', 'while (', 'catch (', '&&', '||', '?']) {
    var from = 0;
    while (true) {
      final at = body.indexOf(token, from);
      if (at < 0) break;
      score++;
      from = at + token.length;
    }
  }
  return score;
}

void main() {
  test('[REQ-DOC-005] offline pet push failure still queues a signed-in household file add',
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
    )..online = false;
    final files = MobileHouseholdScreenFiles(
      client,
      beforeWrite: () async {
        throw StateError('push failed');
      },
    );
    final notice = await files.addDocument(
      id: DocumentId('offline-add'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: const [0x25, 0x50, 0x44, 0x46],
      kind: LocalDocKind.petDocument,
    );
    expect(notice == null || notice.contains('pending'), isTrue);
    expect(client.localBytes(DocumentId('offline-add')), isNotNull);
    expect(client.pendingUploads, contains('offline-add'));
    expect(files.lastAddedDocumentId?.value, 'offline-add');
  });

  test('[REQ-DOC-005] a pending replacement photo deletes the previous photo after it lands',
      () async {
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
    final primer = _primer(
      repo: CimientosRepository(db),
      store: store,
      files: files,
    );
    await primer.saveFullProfile(name: 'Luna', species: 'cat');
    await primer.saveProfilePhoto();
    expect(api.remote, hasLength(1));
    final firstId = api.remote.keys.single;
    api.failNextUpload = true;
    await primer.saveProfilePhoto();
    expect(api.remote.containsKey(firstId), isTrue);
    await files.flushPending();
    await primer.completePendingPhotoReplace();
    expect(api.remote.containsKey(firstId), isFalse);
    expect(api.remote, hasLength(1));
  });

  test('[REQ-DOC-007] mobile catalog refresh reapplies the household file cap', () {
    final main = File('lib/main.dart').readAsStringSync();
    final gate = File('lib/feature_soft_gate_flow.dart').readAsStringSync();
    expect(main, contains('applyCatalogLimits'));
    expect(gate, contains('afterCatalogSync'));
  });

  test('[REQ-DOC-005] quickSave stays within cyclomatic complexity 10', () {
    expect(_quickSaveComplexity(), lessThanOrEqualTo(10));
  });
}
