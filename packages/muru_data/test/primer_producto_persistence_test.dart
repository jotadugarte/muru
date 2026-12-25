import 'package:muru_data/muru_data.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:test/test.dart';

/// REQ-PET-002, REQ-FEED-001, REQ-CAL-001, REQ-SAL-001, REQ-DOC-001
void main() {
  late MuruDatabase db;
  late CimientosRepository repo;

  setUp(() async {
    db = MuruDatabase.memory();
    repo = CimientosRepository(db);
    await repo.createHouseholdWithOwner(
      userId: UserId('u1'),
      email: EmailAddress('o@muru.app'),
      householdId: HouseholdId('h1'),
      participantId: ParticipantId('p1'),
      passwordHash: PasswordHash('fixture\$test'),
    );
  });

  tearDown(() async {
    await db.close();
  });

  test('persists full pet profile + archive flag [REQ-PET-002]', () async {
    await repo.upsertPetProfile(
      PetProfile(
        id: PetId('pet1'),
        householdId: HouseholdId('h1'),
        species: SpeciesCode('cat'),
        name: 'Michi',
        physique: 'slim',
        ageLabel: '2y',
        personality: 'shy',
        likes: 'lap',
        fears: 'dogs',
        treatsToysFood: 'tuna',
        careInstructions: 'gentle',
        medicalNotes: 'none',
        photo: PhotoRef('/michi.jpg'),
        archived: false,
      ),
      writtenAt: DateTime.utc(2026, 12, 11),
    );
    await repo.setPetArchived(PetId('pet1'), archived: true);
    final loaded = await repo.getPetProfile(PetId('pet1'));
    expect(loaded, isNotNull);
    expect(loaded!.physique, 'slim');
    expect(loaded.photo.path, '/michi.jpg');
    expect(loaded.archived, isTrue);
  });

  test('persists feeding schedules and logs [REQ-FEED-001]', () async {
    await repo.upsertPetProfile(_minimalPet('pet1'), writtenAt: DateTime.utc(2026, 1, 1));
    await repo.saveFeedingSchedule(
      FeedingSchedule(
        id: FeedingScheduleId('s1'),
        petId: PetId('pet1'),
        label: 'morning',
        portion: PortionAmount(value: 40, unit: 'g'),
      ),
    );
    await repo.saveFeedingLog(
      FeedingLog(
        scheduleId: FeedingScheduleId('s1'),
        petId: PetId('pet1'),
        outcome: FeedingOutcome.ateAll,
        completedBy: ParticipantId('p1'),
        at: DateTime.utc(2026, 12, 11, 8),
        note: 'ok',
      ),
    );
    final schedules = await repo.feedingSchedulesFor(PetId('pet1'));
    expect(schedules, hasLength(1));
    final logs = await repo.feedingLogsFor(FeedingScheduleId('s1'));
    expect(logs.single.outcome, FeedingOutcome.ateAll);
  });

  test('persists calendar events with external ids [REQ-CAL-003]', () async {
    await repo.saveCalendarEvent(
      CalendarEvent(
        id: CalendarEventId('e1'),
        householdId: HouseholdId('h1'),
        petId: PetId('pet1'),
        kind: EventKind.vet,
        title: 'Checkup',
        startsAt: DateTime.utc(2026, 12, 20),
        status: CalendarEventStatus.pending,
        externalGoogleId: 'g-1',
        externalAppleId: 'a-1',
      ),
    );
    final events = await repo.calendarEventsForHousehold(HouseholdId('h1'));
    expect(events.single.externalGoogleId, 'g-1');
    expect(events.single.kind, EventKind.vet);
  });

  test('persists minimal Salud + document metadata [REQ-SAL-001][REQ-DOC-001]', () async {
    await repo.upsertPetProfile(_minimalPet('pet1'), writtenAt: DateTime.utc(2026, 1, 1));
    await repo.saveMedication(
      ActiveMedication(
        id: MedicationId('m1'),
        petId: PetId('pet1'),
        name: 'Med',
        doseText: '1',
      ),
    );
    await repo.saveVaccine(
      VaccineRecord(
        id: VaccineRecordId('v1'),
        petId: PetId('pet1'),
        name: 'Rabies',
        dueAt: DateTime.utc(2027, 1, 1),
      ),
    );
    await repo.saveLocalDocumentMeta(
      LocalDocument(
        id: DocumentId('d1'),
        petId: PetId('pet1'),
        mimeType: MimeType.pdf,
        path: FilePath('/d1.pdf'),
        size: StorageBytes(12),
        kind: LocalDocKind.petDocument,
      ),
    );
    expect((await repo.medicationsFor(PetId('pet1'))).single.name, 'Med');
    expect((await repo.vaccinesFor(PetId('pet1'))).single.name, 'Rabies');
    expect((await repo.documentsFor(PetId('pet1'))).single.path.value, '/d1.pdf');
  });
}

PetProfile _minimalPet(String id) => PetProfile(
      id: PetId(id),
      householdId: HouseholdId('h1'),
      species: SpeciesCode('dog'),
      name: 'Pet$id',
      physique: 'm',
      ageLabel: '1y',
      personality: 'c',
      likes: 'l',
      fears: 'f',
      treatsToysFood: 't',
      careInstructions: 'i',
      medicalNotes: 'n',
      photo: PhotoRef('/$id.jpg'),
      archived: false,
    );
