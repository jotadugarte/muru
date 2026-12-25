import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_household_web/app_bootstrap.dart';
import 'package:muru_household_web/household_web_documents_home.dart';
import 'package:muru_household_web/household_web_files.dart';
import 'package:muru_mobile/household_file_sync.dart';
import 'package:muru_mobile/l10n/app_localizations.dart';
import 'package:muru_mobile/salud_completa_flow.dart';

class _PaceApi extends FakeHouseholdFileApi {
  @override
  Future<void> upload({
    required DocumentId id,
    required List<int> bytes,
    required MimeType mimeType,
    PetId? petId,
    LocalDocKind kind = LocalDocKind.petDocument,
    bool retry = false,
  }) {
    throw HouseholdFileRejectedException('upload_pace');
  }
}

void main() {
  testWidgets('[REQ-DOC-003] web Documents ZIP download delivers the archive', (tester) async {
    final api = FakeHouseholdFileApi();
    final boot = HouseholdWebBootstrap(fileApi: api);
    addTearDown(boot.db.close);
    await boot.primer.addLocalDoc(sizeBytes: 20);
    Uint8List? downloaded;
    await tester.pumpWidget(
      MaterialApp(
        home: HouseholdWebDocumentsHome(
          zip: boot.zip,
          files: boot.webFiles,
          download: (bytes, name) async {
            downloaded = bytes;
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Export household ZIP'));
    await tester.pumpAndSettle();
    expect(downloaded, isNotNull);
    expect(downloaded, isNotEmpty);
    expect(find.text('Status: shared'), findsOneWidget);
  });

  test('[REQ-DOC-007] web 429 pace reject is not queued for retry', () async {
    final client = HouseholdWebFileClient(
      api: _PaceApi(),
      upload: HouseholdDocumentUpload(
        maxFileSizeBytes: StorageBytes(10 * 1024 * 1024),
        heicConverter: FakeHeicConverter(jpegBytes: const [1, 2, 3]),
      ),
    );
    await client.add(
      id: DocumentId('pace-web'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: const [0x25, 0x50, 0x44, 0x46],
    );
    expect(client.canRetry, isFalse);
    expect(client.error, contains('Wait'));
  });

  test('[REQ-DOC-005] rememberListed does not duplicate the same DocumentId', () {
    final client = HouseholdWebFileClient(
      api: FakeHouseholdFileApi(),
      upload: HouseholdDocumentUpload(
        maxFileSizeBytes: StorageBytes(10 * 1024 * 1024),
        heicConverter: FakeHeicConverter(jpegBytes: const [1, 2, 3]),
      ),
    );
    client.rememberListed(DocumentId('d1'), PetId('luna'));
    client.rememberListed(DocumentId('d1'), PetId('luna'));
    expect(client.listedIds, hasLength(1));
  });

  testWidgets('[REQ-DOC-005] web Salud refreshes household files when opened', (tester) async {
    final api = FakeHouseholdFileApi();
    await api.upload(
      id: DocumentId('web-health'),
      bytes: const [0x25, 0x50, 0x44, 0x46],
      mimeType: MimeType.pdf,
      petId: PetId('luna'),
      kind: LocalDocKind.health,
    );
    final boot = HouseholdWebBootstrap(fileApi: api);
    addTearDown(boot.db.close);
    await tester.pumpWidget(
      MaterialApp(home: SaludCompletaHome(controller: boot.salud)),
    );
    await tester.pumpAndSettle();
    expect(
      boot.docs.healthVaultFor(PetId('luna')).map((d) => d.id.value),
      contains('web-health'),
    );
  });

  test('[REQ-DOC-003] exportHousehold stays within 60 lines', () {
    final src = File('lib/household_web_zip.dart').readAsStringSync();
    final start = src.indexOf('Future<Uint8List?> exportHousehold()');
    expect(start, greaterThan(0));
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
    expect(src.substring(start, end + 1).split('\n').length, lessThanOrEqualTo(60));
  });
}
