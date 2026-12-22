import 'package:drift/drift.dart';
import 'package:muru_data/muru_data.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_sync/muru_sync.dart';
import 'package:muru_sync_contracts/muru_sync_contracts.dart';
import 'package:test/test.dart';

PetProfile _pet(String name) => PetProfile(
      id: PetId('pet1'),
      householdId: HouseholdId('h1'),
      species: SpeciesCode('cat'),
      name: name,
      physique: '',
      ageLabel: '',
      personality: '',
      likes: '',
      fears: '',
      treatsToysFood: '',
      careInstructions: '',
      medicalNotes: '',
      photo: PhotoRef('/m.jpg'),
      archived: false,
    );

/// REQ-SYNC-004 — client round-trip for Incidents
void main() {
  late MuruDatabase dbA;
  late MuruDatabase dbB;
  late CimientosRepository repoA;
  late CimientosRepository repoB;
  late SharedFakeSyncApi api;
  late SyncClient clientA;
  late SyncClient clientB;

  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  setUp(() async {
    dbA = MuruDatabase.memory();
    dbB = MuruDatabase.memory();
    repoA = CimientosRepository(dbA);
    repoB = CimientosRepository(dbB);
    api = SharedFakeSyncApi();
    clientA = SyncClient(repo: repoA, api: api);
    clientB = SyncClient(repo: repoB, api: api);
    await repoA.createHouseholdWithOwner(
      userId: UserId('u1'),
      email: EmailAddress('a@b.co'),
      householdId: HouseholdId('h1'),
      participantId: ParticipantId('p1'),
      passwordHash: PasswordHash('fixture\$test'),
    );
    await repoB.createHouseholdWithOwner(
      userId: UserId('u1'),
      email: EmailAddress('a@b.co'),
      householdId: HouseholdId('h1'),
      participantId: ParticipantId('p1'),
      passwordHash: PasswordHash('fixture\$test'),
    );
  });

  tearDown(() async {
    await dbA.close();
    await dbB.close();
  });

  test('two devices converge on Incident + clinicalNoteId [REQ-SYNC-004]',
      () async {
    await repoA.upsertPetProfile(
      _pet('Luna'),
      writtenAt: DateTime.utc(2026, 12, 11, 10),
    );
    await repoA.saveClinicalNote(
      ClinicalNote(
        id: ClinicalNoteId('n-bridge'),
        petId: PetId('pet1'),
        author: ParticipantId('p1'),
        label: ClinicalNoteLabel.note,
        body: 'vomited after meal',
        recordedAt: DateTime.utc(2026, 12, 11, 9),
      ),
      writtenAt: DateTime.utc(2026, 12, 11, 10),
    );
    await repoA.saveIncident(
      Incident(
        id: IncidentId('inc1'),
        petId: PetId('pet1'),
        author: ParticipantId('p1'),
        kind: IncidentKindCode.vomit,
        occurredAt: DateTime.utc(2026, 12, 11, 9),
        severity: IncidentSeverity.mild,
        clinicalNoteId: ClinicalNoteId('n-bridge'),
      ),
      writtenAt: DateTime.utc(2026, 12, 11, 10),
    );

    await clientA.pushIncidents(HouseholdId('h1'));
    await clientB.pullRemote();

    final remote = (await repoB.incidentsFor(PetId('pet1'))).single;
    expect(remote.kind.wire, 'vomit');
    expect(remote.severity!.wire, 'mild');
    expect(remote.clinicalNoteId!.value, 'n-bridge');
    expect(
      SyncEntityTypes.neverSyncedBinary.contains('local_document_bytes'),
      isTrue,
    );
    expect(
      SyncEntityTypes.incidentsStructured.contains(SyncEntityTypes.incident),
      isTrue,
    );
  });

  test('missing remote note is tolerated on incident pull [REQ-SYNC-004]',
      () async {
    await repoA.upsertPetProfile(
      _pet('Luna'),
      writtenAt: DateTime.utc(2026, 12, 11, 10),
    );
    await repoA.saveIncident(
      Incident(
        id: IncidentId('inc2'),
        petId: PetId('pet1'),
        author: ParticipantId('p1'),
        kind: IncidentKindCode.cough,
        occurredAt: DateTime.utc(2026, 12, 11, 9),
        clinicalNoteId: ClinicalNoteId('missing-note'),
      ),
      writtenAt: DateTime.utc(2026, 12, 11, 10),
    );
    await clientA.pushIncidents(HouseholdId('h1'));
    await clientB.pullRemote();
    final remote = (await repoB.incidentsFor(PetId('pet1'))).single;
    expect(remote.clinicalNoteId!.value, 'missing-note');
    expect(await repoB.clinicalNotesFor(PetId('pet1')), isEmpty);
  });

  test('offline dual-edit LWW on incident [REQ-SYNC-004]', () async {
    final older = DateTime.utc(2026, 12, 11, 9);
    final newer = DateTime.utc(2026, 12, 11, 11);
    await repoA.upsertPetProfile(_pet('A'), writtenAt: older);
    await repoB.upsertPetProfile(_pet('B'), writtenAt: newer);
    await repoA.saveIncident(
      Incident(
        id: IncidentId('inc1'),
        petId: PetId('pet1'),
        author: ParticipantId('p1'),
        kind: IncidentKindCode.diarrhea,
        occurredAt: DateTime.utc(2026, 1, 1),
        note: IncidentNote('old'),
      ),
      writtenAt: older,
    );
    await repoB.saveIncident(
      Incident(
        id: IncidentId('inc1'),
        petId: PetId('pet1'),
        author: ParticipantId('p1'),
        kind: IncidentKindCode.diarrhea,
        occurredAt: DateTime.utc(2026, 1, 1),
        note: IncidentNote('new'),
      ),
      writtenAt: newer,
    );
    await clientA.pushIncidents(HouseholdId('h1'));
    await clientB.pushIncidents(HouseholdId('h1'));
    await clientA.pullRemote();
    expect((await repoA.incidentsFor(PetId('pet1'))).single.note!.value, 'new');
  });
}

class SharedFakeSyncApi implements SyncApi {
  final List<Map<String, Object?>> _rows = [];
  int serverRevision = 0;

  @override
  Future<void> push(List<Map<String, Object?>> rows) async {
    for (final row in rows) {
      final type = row['entityType']! as String;
      final id = row['entityId']! as String;
      final writtenAt = DateTime.parse(row['writtenAt']! as String);
      final idx = _rows.indexWhere(
        (r) => r['entityType'] == type && r['entityId'] == id,
      );
      if (idx >= 0) {
        final existing = DateTime.parse(_rows[idx]['writtenAt']! as String);
        final decision = LwwDecision.choose(
          incomingWrittenAt: writtenAt,
          existingWrittenAt: existing,
        );
        if (!decision.winnerIsIncoming) continue;
        _rows[idx] = {...row, 'revision': ++serverRevision};
      } else {
        _rows.add({...row, 'revision': ++serverRevision});
      }
    }
  }

  @override
  Future<List<Map<String, Object?>>> pull({required int afterRevision}) async {
    return [
      for (final row in _rows)
        if ((row['revision'] as int) > afterRevision)
          Map<String, Object?>.from(row),
    ];
  }

  @override
  Future<List<CachedPlanTier>> fetchCatalog() async => [
        CachedPlanTier(tier: PlanTier.free, maxSeats: 4),
      ];
}
