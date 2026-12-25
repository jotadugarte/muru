import 'package:drift/drift.dart';
import 'package:muru_data/muru_data.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_sync/muru_sync.dart';
import 'package:test/test.dart';

class _CaptureSyncApi implements SyncApi {
  final pushed = <Map<String, Object?>>[];

  @override
  Future<void> push(List<Map<String, Object?>> rows) async {
    pushed.addAll(rows);
  }

  @override
  Future<List<Map<String, Object?>>> pull({required int afterRevision}) async =>
      const [];

  @override
  Future<List<CachedPlanTier>> fetchCatalog() async => const [];
}

Future<CimientosRepository> _repoWithPet() async {
  final db = MuruDatabase.memory();
  final repo = CimientosRepository(db);
  await repo.upsertPetProfile(
    PetProfile(
      id: PetId('pet1'),
      householdId: HouseholdId('h1'),
      species: SpeciesCode('cat'),
      name: 'Michi',
      physique: '',
      ageLabel: '',
      personality: '',
      likes: '',
      fears: '',
      treatsToysFood: '',
      careInstructions: '',
      medicalNotes: '',
      photo: PhotoRef(''),
      archived: false,
      preferredWeightUnit: WeightUnit.lb,
    ),
    writtenAt: DateTime.utc(2026, 12, 22),
  );
  return repo;
}

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  test('[REQ-SYNC-001] a /photos/ device path is omitted from the sync payload', () async {
    final repo = await _repoWithPet();
    await repo.saveLocalDocumentMeta(
      LocalDocument(
        id: DocumentId('photo-1'),
        petId: PetId('pet1'),
        mimeType: MimeType.jpeg,
        path: FilePath('/photos/photo-1.jpg'),
        size: StorageBytes(4),
        kind: LocalDocKind.profilePhoto,
      ),
      writtenAt: DateTime.utc(2026, 12, 22),
    );
    final api = _CaptureSyncApi();
    final client = SyncClient(repo: repo, api: api);
    await client.pushPrimerProducto(HouseholdId('h1'));
    final row = api.pushed.firstWhere((item) => item['entityId'] == 'photo-1');
    final payload = row['payload']! as Map;
    expect(payload.containsKey('path'), isFalse);
  });

  test('[REQ-DOC-005] every document-delete tomb is pushed past the first 1000', () async {
    final repo = await _repoWithPet();
    const max = 1001;
    for (var i = 0; i < max; i++) {
      final id = DocumentId('tomb-$i');
      await repo.saveLocalDocumentMeta(
        LocalDocument(
          id: id,
          petId: PetId('pet1'),
          mimeType: MimeType.pdf,
          path: FilePath('/doc-$i.pdf'),
          size: StorageBytes(4),
          kind: LocalDocKind.petDocument,
        ),
        writtenAt: DateTime.utc(2026, 12, 22),
      );
      await repo.deleteLocalDocumentMeta(id);
    }
    final api = _CaptureSyncApi();
    final client = SyncClient(repo: repo, api: api);
    await client.pushDocumentMetaDeletes(HouseholdId('h1'));
    final tombs = [
      for (final row in api.pushed)
        if ((row['payload'] as Map)['deleted'] == true) row,
    ];
    expect(tombs, hasLength(1001));
  });
}
