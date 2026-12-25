import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:muru_data/muru_data.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_mobile/household_file_sync.dart';
import 'package:muru_mobile/household_screen_files.dart';
import 'package:muru_mobile/http_household_file_api.dart';
import 'package:muru_mobile/primer_producto_flow.dart';
import 'package:muru_mobile/salud_completa_flow.dart';

class _StoreThenFailApi extends FakeHouseholdFileApi {
  var failExists = false;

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
    throw StateError('upload_failed');
  }

  @override
  Future<bool> exists(DocumentId id) async {
    if (failExists) return false;
    return super.exists(id);
  }
}

class _DeletedRejectApi extends FakeHouseholdFileApi {
  var rejectOnce = true;

  @override
  Future<void> upload({
    required DocumentId id,
    required List<int> bytes,
    required MimeType mimeType,
    PetId? petId,
    LocalDocKind kind = LocalDocKind.petDocument,
    bool retry = false,
  }) async {
    if (rejectOnce) {
      rejectOnce = false;
      throw HouseholdFileRejectedException('deleted');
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

void main() {
  test('[REQ-DOC-005] phone delete cancels a pending upload of the same id', () async {
    final api = FakeHouseholdFileApi()..failNextUpload = true;
    final client = HouseholdFileMobileClient(
      api: api,
      store: LocalDocumentStore(limit: StorageBytes(10 * 1024 * 1024)),
      upload: HouseholdDocumentUpload(
        maxFileSizeBytes: StorageBytes(10 * 1024 * 1024),
        heicConverter: FakeHeicConverter(jpegBytes: const [1, 2, 3]),
      ),
    );
    await client.add(
      id: DocumentId('pend-del'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: const [1, 2, 3, 4],
      kind: LocalDocKind.petDocument,
    );
    expect(client.pendingUploads, contains('pend-del'));
    await client.delete(DocumentId('pend-del'));
    expect(client.pendingUploads, isEmpty);
    await client.flushPending();
    expect(api.remote.containsKey('pend-del'), isFalse);
  });

  test('[REQ-DOC-005] pending retry after a failed exists check does not restore a delete',
      () async {
    final api = _StoreThenFailApi()..failExists = true;
    final client = HouseholdFileMobileClient(
      api: api,
      store: LocalDocumentStore(limit: StorageBytes(10 * 1024 * 1024)),
      upload: HouseholdDocumentUpload(
        maxFileSizeBytes: StorageBytes(10 * 1024 * 1024),
        heicConverter: FakeHeicConverter(jpegBytes: const [1, 2, 3]),
      ),
    );
    await client.add(
      id: DocumentId('late-miss'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: const [1, 2, 3, 4],
      kind: LocalDocKind.petDocument,
    );
    expect(api.remote.containsKey('late-miss'), isTrue);
    await api.delete(DocumentId('late-miss'));
    api.failExists = false;
    await client.flushPending();
    await client.refreshListed();
    expect(api.remote.containsKey('late-miss'), isFalse);
  });

  test('[REQ-DOC-005] 409 deleted drops the local copy and leftovers do not restore it',
      () async {
    final api = _DeletedRejectApi();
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
      id: DocumentId('gone-409'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: const [1, 2, 3, 4],
      kind: LocalDocKind.petDocument,
    );
    expect(client.localBytes(DocumentId('gone-409')), isNull);
    await client.refreshListed();
    expect(api.remote.containsKey('gone-409'), isFalse);
  });

  test('[REQ-DOC-005] second Primer and health-vault adds store distinct files', () async {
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
    final first = primer.lastDocId!;
    await primer.addLocalDoc(sizeBytes: 20);
    final second = primer.lastDocId!;
    expect(second, isNot(first));
    expect(api.remote.containsKey(first.value), isTrue);
    expect(api.remote.containsKey(second.value), isTrue);

    final salud = SaludCompletaController(
      repo: repo,
      documentStore: store,
      roster: PetRoster(householdId: HouseholdId('h-sc'), maxActivePets: 4),
      actor: ParticipantId('p-sc'),
      householdFiles: MobileHouseholdScreenFiles(files),
    );
    await salud.ensurePet(archived: false);
    await salud.addHealthDoc();
    await salud.addHealthDoc();
    final healthDocs = store
        .documentsFor(PetId('pet-sc'))
        .where((d) => d.kind == LocalDocKind.health)
        .toList();
    expect(healthDocs.length, 2);
  });

  test('[REQ-DOC-005] list failure is not treated as a missing household file', () async {
    final api = HttpHouseholdFileApi(
      baseUrl: 'https://example.test',
      authToken: 't',
      client: MockClient((request) async {
        return http.Response('nope', 500);
      }),
    );
    await expectLater(api.exists(DocumentId('any')), throwsA(anything));
  });
}
