import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_household_web/app_bootstrap.dart';
import 'package:muru_household_web/household_web_documents_home.dart';
import 'package:muru_household_web/household_web_files.dart';
import 'package:muru_household_web/web_household_screen_files.dart';
import 'package:muru_mobile/household_file_sync.dart';

void main() {
  test('[REQ-DOC-005] web failed session write gate blocks household file delete', () async {
    final api = FakeHouseholdFileApi();
    final client = HouseholdWebFileClient(
      api: api,
      upload: HouseholdDocumentUpload(
        maxFileSizeBytes: StorageBytes(10 * 1024 * 1024),
        heicConverter: FakeHeicConverter(jpegBytes: const [1, 2, 3]),
      ),
    );
    await client.add(
      id: DocumentId('web-lookup-del'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: const [1, 2, 3, 4],
      kind: LocalDocKind.petDocument,
    );
    final files = WebHouseholdScreenFiles(
      client,
      beforeWrite: () async {
        throw StateError('session lookup failed');
      },
    );
    final notice = await files.deleteDocument(DocumentId('web-lookup-del'));
    expect(notice, isNotNull);
    expect(api.remote.containsKey('web-lookup-del'), isTrue);
  });

  testWidgets('[REQ-DOC-005] web Documents delete stops when the session write gate fails',
      (tester) async {
    final api = FakeHouseholdFileApi();
    final boot = HouseholdWebBootstrap(fileApi: api);
    addTearDown(boot.db.close);
    await boot.primer.addLocalDoc(sizeBytes: 20);
    expect(api.remote, isNotEmpty);
    await tester.pumpWidget(
      MaterialApp(
        home: HouseholdWebDocumentsHome(
          zip: boot.zip,
          files: boot.webFiles,
          beforeWrite: () async {
            throw StateError('session lookup failed');
          },
        ),
      ),
    );
    await tester.tap(find.text('Delete household file'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirm delete'));
    await tester.pumpAndSettle();
    expect(api.remote, isNotEmpty);
    expect(
      find.text('Status: Could not confirm household session; retry'),
      findsOneWidget,
    );
  });
}
