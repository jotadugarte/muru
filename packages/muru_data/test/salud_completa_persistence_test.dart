import 'package:muru_data/muru_data.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:test/test.dart';

PetProfile _pet(String id) => PetProfile(
      id: PetId(id),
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
    );

/// REQ-SAL-002…008 / REQ-SYNC-003 — Salud completa Drift persistence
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
    await repo.upsertPetProfile(_pet('pet1'), writtenAt: DateTime.utc(2026, 1, 1));
  });

  tearDown(() async {
    await db.close();
  });

  test('[REQ-SAL-002] persists extended Salud + weight/notes/labs/plans', () async {
    await repo.saveMedication(
      ActiveMedication(
        id: MedicationId('m1'),
        petId: PetId('pet1'),
        name: 'Gabapentin',
        doseText: '50mg',
        status: MedicationStatus.completed,
        endedAt: DateTime.utc(2026, 11, 1),
        note: 'course done',
      ),
    );
    await repo.saveVaccine(
      VaccineRecord(
        id: VaccineRecordId('v1'),
        petId: PetId('pet1'),
        name: 'Rabies',
        dueAt: DateTime.utc(2026, 1, 1),
        status: VaccineStatus.applied,
        appliedAt: DateTime.utc(2026, 1, 2),
      ),
    );
    await repo.saveWeightEntry(
      WeightEntry(
        id: WeightEntryId('w1'),
        petId: PetId('pet1'),
        amount: WeightAmount(value: 5.2, unit: WeightUnit.kg),
        recordedAt: DateTime.utc(2026, 12, 1),
      ),
    );
    await repo.saveClinicalNote(
      ClinicalNote(
        id: ClinicalNoteId('n1'),
        petId: PetId('pet1'),
        author: ParticipantId('p1'),
        label: ClinicalNoteLabel.note,
        body: 'Observed sneezing',
        recordedAt: DateTime.utc(2026, 12, 2),
      ),
    );
    await repo.saveLabResult(
      LabResult(
        id: LabResultId('lab1'),
        petId: PetId('pet1'),
        title: 'CBC',
        recordedAt: DateTime.utc(2026, 12, 3),
        analytes: [
          LabAnalyte(name: 'WBC', valueText: '9', unitText: 'k'),
        ],
      ),
    );
    await repo.saveTreatmentPlan(
      TreatmentPlanRecord(
        id: TreatmentPlanId('tp1'),
        petId: PetId('pet1'),
        name: 'Drops',
        instructions: 'BID',
        startsAt: DateTime.utc(2026, 12, 4),
        status: TreatmentPlanStatus.active,
      ),
      linkedEventIds: {CalendarEventId('e1')},
    );

    expect((await repo.medicationsFor(PetId('pet1'))).single.status,
        MedicationStatus.completed);
    expect((await repo.vaccinesFor(PetId('pet1'))).single.status,
        VaccineStatus.applied);
    expect((await repo.weightEntriesFor(PetId('pet1'))).single.amount.value, 5.2);
    expect((await repo.clinicalNotesFor(PetId('pet1'))).single.body,
        'Observed sneezing');
    expect((await repo.labResultsFor(PetId('pet1'))).single.analytes.single.name,
        'WBC');
    expect((await repo.treatmentPlansFor(PetId('pet1'))).single.name, 'Drops');
    final linked = (await repo.treatmentPlansWithWrittenAt(PetId('pet1')))
        .single
        .linked;
    expect(linked.single.value, 'e1');
    final pet = await repo.getPetProfile(PetId('pet1'));
    expect(pet!.preferredWeightUnit, WeightUnit.lb);
  });

  test('[REQ-SYNC-003] rejected calendar LWW does not merge plan links', () async {
    await repo.saveTreatmentPlan(
      TreatmentPlanRecord(
        id: TreatmentPlanId('tp1'),
        petId: PetId('pet1'),
        name: 'Plan',
        instructions: 'BID',
        startsAt: DateTime.utc(2026, 12, 4),
        status: TreatmentPlanStatus.active,
      ),
      writtenAt: DateTime.utc(2026, 12, 11, 10),
    );
    await repo.saveCalendarEvent(
      CalendarEvent(
        id: CalendarEventId('e1'),
        householdId: HouseholdId('h1'),
        petId: PetId('pet1'),
        kind: EventKind.medication,
        title: 'Winner',
        startsAt: DateTime.utc(2026, 12, 5),
        status: CalendarEventStatus.pending,
      ),
      writtenAt: DateTime.utc(2026, 12, 11, 12),
    );
    await repo.saveCalendarEvent(
      CalendarEvent(
        id: CalendarEventId('e1'),
        householdId: HouseholdId('h1'),
        petId: PetId('pet1'),
        kind: EventKind.medication,
        title: 'Loser',
        startsAt: DateTime.utc(2026, 12, 5),
        status: CalendarEventStatus.pending,
        linkedTreatmentPlanId: TreatmentPlanId('tp1'),
      ),
      writtenAt: DateTime.utc(2026, 12, 11, 11),
    );
    final event =
        (await repo.calendarEventsForHousehold(HouseholdId('h1'))).single;
    expect(event.title, 'Winner');
    expect(event.linkedTreatmentPlanId, isNull);
    final linked =
        (await repo.treatmentPlansWithWrittenAt(PetId('pet1'))).single.linked;
    expect(linked, isEmpty);
  });

  test('[REQ-SYNC-003] calendar-before-plan backfills links; null update preserves writtenAt',
      () async {
    await repo.saveCalendarEvent(
      CalendarEvent(
        id: CalendarEventId('e2'),
        householdId: HouseholdId('h1'),
        petId: PetId('pet1'),
        kind: EventKind.medication,
        title: 'Dose',
        startsAt: DateTime.utc(2026, 12, 5),
        status: CalendarEventStatus.pending,
        linkedTreatmentPlanId: TreatmentPlanId('tp2'),
      ),
      writtenAt: DateTime.utc(2026, 12, 11, 10),
    );
    await repo.saveTreatmentPlan(
      TreatmentPlanRecord(
        id: TreatmentPlanId('tp2'),
        petId: PetId('pet1'),
        name: 'Late plan',
        instructions: 'QD',
        startsAt: DateTime.utc(2026, 12, 4),
        status: TreatmentPlanStatus.active,
      ),
      writtenAt: DateTime.utc(2026, 12, 11, 11),
    );
    var item =
        (await repo.treatmentPlansWithWrittenAt(PetId('pet1'))).single;
    expect(item.linked.map((e) => e.value), contains('e2'));
    final planClock = item.writtenAt;

    await repo.saveCalendarEvent(
      CalendarEvent(
        id: CalendarEventId('e3'),
        householdId: HouseholdId('h1'),
        petId: PetId('pet1'),
        kind: EventKind.medication,
        title: 'Dose 2',
        startsAt: DateTime.utc(2026, 12, 6),
        status: CalendarEventStatus.pending,
        linkedTreatmentPlanId: TreatmentPlanId('tp2'),
      ),
      writtenAt: DateTime.utc(2026, 12, 11, 12),
    );
    item = (await repo.treatmentPlansWithWrittenAt(PetId('pet1'))).single;
    expect(item.linked.map((e) => e.value), containsAll(['e2', 'e3']));
    expect(item.writtenAt, planClock);
  });

  test('[REQ-SAL-005] deleting a household file marks the lab attachment missing after reload',
      () async {
    final db = MuruDatabase.memory();
    final repo = CimientosRepository(db);
    await repo.upsertPetProfile(_pet('pet1'), writtenAt: DateTime.utc(2026, 1, 1));
    await repo.saveLabResult(
      LabResult(
        id: LabResultId('lab-miss'),
        petId: PetId('pet1'),
        title: 'CBC',
        recordedAt: DateTime.utc(2026, 12, 3),
        analytes: [
          LabAnalyte(name: 'WBC', valueText: '9', unitText: 'k'),
        ],
        attachmentId: DocumentId('pdf1'),
      ),
    );
    await repo.deleteLocalDocumentMeta(DocumentId('pdf1'));
    final lab = (await repo.labResultsFor(PetId('pet1')))
        .singleWhere((row) => row.id.value == 'lab-miss');
    expect(lab.attachmentMissing, isTrue);
    await db.close();
  });

  test('[REQ-SAL-005] marking a lab attachment missing advances the lab writtenAt', () async {
    final db = MuruDatabase.memory();
    final repo = CimientosRepository(db);
    await repo.upsertPetProfile(_pet('pet1'), writtenAt: DateTime.utc(2026, 1, 1));
    final older = DateTime.utc(2026, 12, 3);
    await repo.saveLabResult(
      LabResult(
        id: LabResultId('lab-clock'),
        petId: PetId('pet1'),
        title: 'CBC',
        recordedAt: older,
        analytes: [
          LabAnalyte(name: 'WBC', valueText: '9', unitText: 'k'),
        ],
        attachmentId: DocumentId('pdf-clock'),
      ),
      writtenAt: older,
    );
    await repo.deleteLocalDocumentMeta(DocumentId('pdf-clock'));
    final row = (await repo.labResultsWithWrittenAt(PetId('pet1')))
        .singleWhere((item) => item.lab.id.value == 'lab-clock');
    expect(row.lab.attachmentMissing, isTrue);
    expect(row.writtenAt.isAfter(older), isTrue);
    await db.close();
  });

  test('[REQ-SYNC-003] deleting document metadata records a sync tombstone', () async {
    final db = MuruDatabase.memory();
    final repo = CimientosRepository(db);
    await repo.saveLocalDocumentMeta(
      LocalDocument(
        id: DocumentId('gone'),
        petId: PetId('pet1'),
        mimeType: MimeType.pdf,
        path: FilePath('/gone.pdf'),
        size: StorageBytes(4),
        kind: LocalDocKind.petDocument,
      ),
    );
    await repo.deleteLocalDocumentMeta(DocumentId('gone'));
    final tombs = await repo.documentMetaDeletes();
    expect(tombs.map((t) => t.id.value), contains('gone'));
    await db.close();
  });
}
