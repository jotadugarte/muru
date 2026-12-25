import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:muru_data/muru_data.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_mobile/document_backup_export_flow.dart';
import 'package:muru_mobile/household_file_sync.dart';
import 'package:muru_mobile/household_screen_files.dart';
import 'package:muru_mobile/http_household_file_api.dart';
import 'package:muru_mobile/primer_producto_flow.dart';

void main() {
  test('[REQ-PET-003] archived Documents pet rejects a household file delete', () async {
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
    await primer.addLocalDoc(sizeBytes: 20);
    final id = primer.lastDocId!;
    await repo.setPetArchived(PetId('pet-pp'), archived: true);
    final backup = DocumentBackupExportController(
      documentStore: store,
      actor: ParticipantId('p-pp'),
      householdParticipants: [ParticipantId('p-pp')],
      fileExists: (_) => false,
      bytesForPath: (_) => const [],
      share: (bytes, name) async => ShareOutcome.shared,
      householdFiles: MobileHouseholdScreenFiles(files),
      repo: repo,
    );
    await backup.deleteLastHouseholdFile();
    expect(api.remote[id.value], isNotNull);
    expect(store.allLocalDocuments().any((d) => d.id == id), isTrue);
    final docs = await repo.documentsFor(PetId('pet-pp'));
    expect(docs.any((d) => d.id == id), isTrue);
  });

  test('[REQ-DOC-005] HTTP 401 delete is a permanent reject', () async {
    final api = HttpHouseholdFileApi(
      baseUrl: 'https://example.test',
      authToken: 't',
      client: MockClient((request) async {
        return http.Response('{"error":"unauthorized"}', 401);
      }),
    );
    expect(
      () => api.delete(DocumentId('doc-401')),
      throwsA(isA<HouseholdFileRejectedException>()),
    );
  });

  test('[REQ-DOC-005] HTTP 401 delete keeps the local copy', () async {
    final httpApi = HttpHouseholdFileApi(
      baseUrl: 'https://example.test',
      authToken: 't',
      client: MockClient((request) async {
        if (request.method == 'POST') {
          return http.Response('{}', 200);
        }
        if (request.method == 'DELETE') {
          return http.Response('{"error":"unauthorized"}', 401);
        }
        return http.Response('{}', 404);
      }),
    );
    final store = LocalDocumentStore(limit: StorageBytes(10 * 1024 * 1024));
    final client = HouseholdFileMobileClient(
      api: httpApi,
      store: store,
      upload: HouseholdDocumentUpload(
        maxFileSizeBytes: StorageBytes(10 * 1024 * 1024),
        heicConverter: FakeHeicConverter(jpegBytes: const [1, 2, 3]),
      ),
    );
    await client.add(
      id: DocumentId('keep-401'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: const [1, 2, 3, 4],
      kind: LocalDocKind.petDocument,
    );
    await client.delete(DocumentId('keep-401'));
    expect(client.localBytes(DocumentId('keep-401')), isNotNull);
    expect(client.pendingDeletes, isEmpty);
    expect(client.warning, isNot(contains('pending')));
  });
}
