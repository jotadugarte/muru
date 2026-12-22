import 'package:drift/drift.dart';
import 'package:muru_data/muru_data.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_sync/muru_sync.dart';
import 'package:muru_sync_contracts/muru_sync_contracts.dart';
import 'package:test/test.dart';

/// REQ-SYNC-002 — client round-trip for Primer producto entities
void main() {
  late MuruDatabase dbA;
  late MuruDatabase dbB;
  late CimientosRepository repoA;
  late CimientosRepository repoB;
  late SharedFakeSyncApi api;
  late SyncClient clientA;
  late SyncClient clientB;

  setUpAll(() {
    // Two in-memory DBs in one test process (device A / device B).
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

  test('two devices converge on profile + calendar + med [REQ-SYNC-002]', () async {
    await repoA.upsertPetProfile(
      PetProfile(
        id: PetId('pet1'),
        householdId: HouseholdId('h1'),
        species: SpeciesCode('cat'),
        name: 'Michi',
        physique: 'slim',
        ageLabel: '2y',
        personality: 'shy',
        likes: 'lap',
        fears: 'dog',
        treatsToysFood: 'tuna',
        careInstructions: 'soft',
        medicalNotes: 'none',
        photo: PhotoRef('/m.jpg'),
        archived: false,
      ),
      writtenAt: DateTime.utc(2026, 12, 11, 10),
    );
    await repoA.saveCalendarEvent(
      CalendarEvent(
        id: CalendarEventId('e1'),
        householdId: HouseholdId('h1'),
        petId: PetId('pet1'),
        kind: EventKind.vaccine,
        title: 'Shot',
        startsAt: DateTime.utc(2026, 12, 20),
        status: CalendarEventStatus.pending,
      ),
    );
    await repoA.saveMedication(
      ActiveMedication(
        id: MedicationId('m1'),
        petId: PetId('pet1'),
        name: 'Med',
        doseText: '1',
      ),
    );

    await clientA.pushPrimerProducto(HouseholdId('h1'));
    await clientB.pullRemote();

    final petB = await repoB.getPetProfile(PetId('pet1'));
    expect(petB?.name, 'Michi');
    expect((await repoB.calendarEventsForHousehold(HouseholdId('h1'))).length, 1);
    expect((await repoB.medicationsFor(PetId('pet1'))).single.name, 'Med');
  });

  test('offline dual-edit LWW prefers newer writtenAt [REQ-SYNC-002]', () async {
    final older = DateTime.utc(2026, 12, 11, 9);
    final newer = DateTime.utc(2026, 12, 11, 11);
    await repoA.upsertPetProfile(
      PetProfile(
        id: PetId('pet1'),
        householdId: HouseholdId('h1'),
        species: SpeciesCode('dog'),
        name: 'OldName',
        physique: '',
        ageLabel: '',
        personality: '',
        likes: '',
        fears: '',
        treatsToysFood: '',
        careInstructions: '',
        medicalNotes: '',
        photo: PhotoRef('/a.jpg'),
        archived: false,
      ),
      writtenAt: older,
    );
    await repoB.upsertPetProfile(
      PetProfile(
        id: PetId('pet1'),
        householdId: HouseholdId('h1'),
        species: SpeciesCode('dog'),
        name: 'NewName',
        physique: '',
        ageLabel: '',
        personality: '',
        likes: '',
        fears: '',
        treatsToysFood: '',
        careInstructions: '',
        medicalNotes: '',
        photo: PhotoRef('/b.jpg'),
        archived: false,
      ),
      writtenAt: newer,
    );

    // Stale device pushes first, then fresh device — stored writtenAt must win.
    await clientA.pushPrimerProducto(HouseholdId('h1'));
    await clientB.pushPrimerProducto(HouseholdId('h1'));
    await clientA.pullRemote();

    final petA = await repoA.getPetProfile(PetId('pet1'));
    expect(petA?.name, 'NewName');
    expect(await repoA.petWrittenAt(PetId('pet1')), newer);
  });

  test('feeding log and linkedMedicationId round-trip [REQ-SYNC-002]', () async {
    await repoA.upsertPetProfile(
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
        photo: PhotoRef('/m.jpg'),
        archived: false,
      ),
      writtenAt: DateTime.utc(2026, 12, 11, 10),
    );
    await repoA.saveFeedingSchedule(
      FeedingSchedule(
        id: FeedingScheduleId('s1'),
        petId: PetId('pet1'),
        label: 'morning',
        portion: PortionAmount(value: 40, unit: 'g'),
      ),
      writtenAt: DateTime.utc(2026, 12, 11, 10),
    );
    await repoA.saveFeedingLog(
      FeedingLog(
        scheduleId: FeedingScheduleId('s1'),
        petId: PetId('pet1'),
        outcome: FeedingOutcome.ateAll,
        completedBy: ParticipantId('p1'),
        at: DateTime.utc(2026, 12, 11, 8),
        note: 'ok',
      ),
      id: 'log1',
      writtenAt: DateTime.utc(2026, 12, 11, 10, 5),
    );
    await repoA.saveMedication(
      ActiveMedication(
        id: MedicationId('m1'),
        petId: PetId('pet1'),
        name: 'Med',
        doseText: '1',
      ),
      writtenAt: DateTime.utc(2026, 12, 11, 10),
    );
    await repoA.saveCalendarEvent(
      CalendarEvent(
        id: CalendarEventId('e1'),
        householdId: HouseholdId('h1'),
        petId: PetId('pet1'),
        kind: EventKind.medication,
        title: 'Dose',
        startsAt: DateTime.utc(2026, 12, 12),
        status: CalendarEventStatus.pending,
        linkedMedicationId: MedicationId('m1'),
      ),
      writtenAt: DateTime.utc(2026, 12, 11, 10),
    );

    await clientA.pushPrimerProducto(HouseholdId('h1'));
    await clientB.pullRemote();

    final logs = await repoB.feedingLogsFor(FeedingScheduleId('s1'));
    expect(logs.single.outcome, FeedingOutcome.ateAll);
    final event = (await repoB.calendarEventsForHousehold(HouseholdId('h1'))).single;
    expect(event.linkedMedicationId?.value, 'm1');
  });
}

/// Shared server fake so two clients see the same rows.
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
        // Match production LWW: incoming wins on equal writtenAt.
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
        if ((row['revision'] as int) > afterRevision) Map<String, Object?>.from(row),
    ];
  }

  @override
  Future<List<CachedPlanTier>> fetchCatalog() async => [
        CachedPlanTier(tier: PlanTier.free, maxSeats: 4),
      ];
}
