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

/// Salud completa Drift persistence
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
    );
    await repo.upsertPetProfile(_pet('pet1'), writtenAt: DateTime.utc(2026, 1, 1));
  });

  tearDown(() async {
    await db.close();
  });

  test('persists extended Salud + weight/notes/labs/plans', () async {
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
}
