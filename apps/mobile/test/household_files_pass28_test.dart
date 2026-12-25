import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_mobile/household_file_sync.dart';
import 'package:muru_mobile/household_screen_files.dart';

void main() {
  test('[REQ-DOC-005] failed session lookup on delete does not remove the household file',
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
      id: DocumentId('lookup-del'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: const [1, 2, 3, 4],
      kind: LocalDocKind.petDocument,
    );
    final files = MobileHouseholdScreenFiles(
      client,
      beforeWrite: () async {
        throw StateError('session lookup failed');
      },
    );
    final notice = await files.deleteDocument(DocumentId('lookup-del'));
    expect(notice, isNotNull);
    expect(notice, isNot(contains('pending')));
    expect(api.remote.containsKey('lookup-del'), isTrue);
    expect(client.localBytes(DocumentId('lookup-del')), isNotNull);
  });

  test('[REQ-DOC-005] failed session lookup does not fall back to MURU_HOUSEHOLD_ID', () {
    final src = File('lib/main.dart').readAsStringSync();
    final start = src.indexOf('Future<HouseholdId?> _resolveSessionHousehold');
    expect(start, greaterThan(0));
    final end = src.indexOf('Future<void> _pushSessionPets', start);
    final resolve = src.substring(start, end);
    expect(resolve, isNot(contains('return fromEnv.isEmpty ? null : HouseholdId(fromEnv);\n}')));
    expect(resolve.trim().endsWith('return null;\n}'), isTrue);
  });

  test('[REQ-DOC-005] schema reference opening list includes version 12', () {
    final src = File('../../docs/core/SCHEMA_REFERENCE.md').readAsStringSync();
    final opening = src.split('\n').take(8).join('\n');
    expect(opening, contains('version **12**'));
  });
}
