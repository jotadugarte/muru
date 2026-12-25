import 'package:muru_data/muru_data.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:test/test.dart';

PetProfile _pet() => PetProfile(
      id: PetId('pet1'),
      householdId: HouseholdId('h1'),
      species: SpeciesCode('cat'),
      name: 'Luna',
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
    );

/// REQ-INC-001/002/003 — Incident Drift persistence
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
    await repo.upsertPetProfile(_pet(), writtenAt: DateTime.utc(2026, 1, 1));
  });

  tearDown(() async {
    await db.close();
  });

  test('[REQ-SAL-004] round-trips core + advanced + clinicalNoteId wire codes', () async {
    await repo.saveIncident(
      Incident(
        id: IncidentId('inc1'),
        petId: PetId('pet1'),
        author: ParticipantId('p1'),
        kind: IncidentKindCode.didNotEat,
        occurredAt: DateTime.utc(2026, 12, 11, 9),
        note: IncidentNote('skipped breakfast'),
        severity: IncidentSeverity.mild,
        durationMinutes: 15,
        durationText: 'brief',
        photoDocumentId: DocumentId('doc-photo'),
        clinicalNoteId: ClinicalNoteId('note-1'),
      ),
      writtenAt: DateTime.utc(2026, 12, 11, 10),
    );
    final loaded = (await repo.incidentsFor(PetId('pet1'))).single;
    expect(loaded.kind.wire, 'did_not_eat');
    expect(loaded.severity!.wire, 'mild');
    expect(loaded.durationMinutes, 15);
    expect(loaded.photoDocumentId!.value, 'doc-photo');
    expect(loaded.clinicalNoteId!.value, 'note-1');
    final stamped = (await repo.incidentsWithWrittenAt(PetId('pet1'))).single;
    expect(stamped.writtenAt, DateTime.utc(2026, 12, 11, 10));
  });
}
