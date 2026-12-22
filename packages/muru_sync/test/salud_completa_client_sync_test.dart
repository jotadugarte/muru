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
      preferredWeightUnit: WeightUnit.kg,
    );

/// REQ-SYNC-003 — client round-trip for Salud completa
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

  test('two devices converge on Salud completa rows [REQ-SYNC-003]', () async {
    await repoA.upsertPetProfile(_pet('Michi'), writtenAt: DateTime.utc(2026, 12, 11, 10));
    await repoA.saveMedication(
      ActiveMedication(
        id: MedicationId('m1'),
        petId: PetId('pet1'),
        name: 'Med',
        doseText: '1',
        status: MedicationStatus.suspended,
      ),
      writtenAt: DateTime.utc(2026, 12, 11, 10),
    );
    await repoA.saveWeightEntry(
      WeightEntry(
        id: WeightEntryId('w1'),
        petId: PetId('pet1'),
        amount: WeightAmount(value: 4.5, unit: WeightUnit.kg),
        recordedAt: DateTime.utc(2026, 12, 1),
      ),
      writtenAt: DateTime.utc(2026, 12, 11, 10),
    );
    await repoA.saveClinicalNote(
      ClinicalNote(
        id: ClinicalNoteId('n1'),
        petId: PetId('pet1'),
        author: ParticipantId('p1'),
        label: ClinicalNoteLabel.diagnosisRecord,
        body: 'Recorded otitis',
        recordedAt: DateTime.utc(2026, 12, 2),
      ),
      writtenAt: DateTime.utc(2026, 12, 11, 10),
    );
    await repoA.saveLabResult(
      LabResult(
        id: LabResultId('lab1'),
        petId: PetId('pet1'),
        title: 'CBC',
        recordedAt: DateTime.utc(2026, 12, 3),
        analytes: [LabAnalyte(name: 'WBC', valueText: '10', unitText: 'k')],
      ),
      writtenAt: DateTime.utc(2026, 12, 11, 10),
    );
    await repoA.saveTreatmentPlan(
      TreatmentPlanRecord(
        id: TreatmentPlanId('tp1'),
        petId: PetId('pet1'),
        name: 'Plan',
        instructions: 'BID',
        startsAt: DateTime.utc(2026, 12, 4),
        status: TreatmentPlanStatus.active,
      ),
      linkedEventIds: {CalendarEventId('e1')},
      writtenAt: DateTime.utc(2026, 12, 11, 10),
    );
    await repoA.saveLocalDocumentMeta(
      LocalDocument(
        id: DocumentId('d1'),
        petId: PetId('pet1'),
        mimeType: MimeType.pdf,
        path: FilePath('/h.pdf'),
        size: StorageBytes(10),
        kind: LocalDocKind.health,
      ),
      writtenAt: DateTime.utc(2026, 12, 11, 10),
    );

    await clientA.pushSaludCompleta(HouseholdId('h1'));
    await clientB.pullRemote();

    expect((await repoB.medicationsFor(PetId('pet1'))).single.status,
        MedicationStatus.suspended);
    expect((await repoB.weightEntriesFor(PetId('pet1'))).single.amount.value, 4.5);
    expect((await repoB.clinicalNotesFor(PetId('pet1'))).single.label,
        ClinicalNoteLabel.diagnosisRecord);
    expect((await repoB.labResultsFor(PetId('pet1'))).single.title, 'CBC');
    expect((await repoB.treatmentPlansFor(PetId('pet1'))).single.name, 'Plan');
    expect((await repoB.documentsFor(PetId('pet1'))).single.kind, LocalDocKind.health);
    expect(
      SyncEntityTypes.neverSyncedBinary.contains('local_document_bytes'),
      isTrue,
    );
  });

  test('calendar linkedTreatmentPlanId merges onto plan links [REQ-SYNC-003]', () async {
    await repoA.upsertPetProfile(_pet('Michi'), writtenAt: DateTime.utc(2026, 12, 11, 10));
    await repoA.saveTreatmentPlan(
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
    await repoA.saveCalendarEvent(
      CalendarEvent(
        id: CalendarEventId('e1'),
        householdId: HouseholdId('h1'),
        petId: PetId('pet1'),
        kind: EventKind.medication,
        title: 'Dose',
        startsAt: DateTime.utc(2026, 12, 5),
        status: CalendarEventStatus.pending,
        linkedTreatmentPlanId: TreatmentPlanId('tp1'),
      ),
      writtenAt: DateTime.utc(2026, 12, 11, 10, 1),
    );

    await clientA.pushSaludCompleta(HouseholdId('h1'));
    await clientB.pullRemote();

    final event = (await repoB.calendarEventsForHousehold(HouseholdId('h1'))).single;
    expect(event.linkedTreatmentPlanId?.value, 'tp1');
    final linked =
        (await repoB.treatmentPlansWithWrittenAt(PetId('pet1'))).single.linked;
    expect(linked.map((e) => e.value), contains('e1'));
  });

  test('offline dual-edit LWW on weight entry [REQ-SYNC-003]', () async {
    final older = DateTime.utc(2026, 12, 11, 9);
    final newer = DateTime.utc(2026, 12, 11, 11);
    await repoA.upsertPetProfile(_pet('A'), writtenAt: older);
    await repoB.upsertPetProfile(_pet('B'), writtenAt: newer);
    await repoA.saveWeightEntry(
      WeightEntry(
        id: WeightEntryId('w1'),
        petId: PetId('pet1'),
        amount: WeightAmount(value: 4, unit: WeightUnit.kg),
        recordedAt: DateTime.utc(2026, 1, 1),
      ),
      writtenAt: older,
    );
    await repoB.saveWeightEntry(
      WeightEntry(
        id: WeightEntryId('w1'),
        petId: PetId('pet1'),
        amount: WeightAmount(value: 5, unit: WeightUnit.kg),
        recordedAt: DateTime.utc(2026, 1, 1),
      ),
      writtenAt: newer,
    );

    await clientA.pushSaludCompleta(HouseholdId('h1'));
    await clientB.pushSaludCompleta(HouseholdId('h1'));
    await clientA.pullRemote();

    expect((await repoA.weightEntriesFor(PetId('pet1'))).single.amount.value, 5);
    expect((await repoA.getPetProfile(PetId('pet1')))?.name, 'B');
  });

  test('lab attachmentMissing syncs to the other device [REQ-SAL-005]', () async {
    await repoA.upsertPetProfile(_pet('Michi'), writtenAt: DateTime.utc(2026, 12, 11, 10));
    await repoA.saveLabResult(
      LabResult(
        id: LabResultId('lab-sync'),
        petId: PetId('pet1'),
        title: 'CBC',
        recordedAt: DateTime.utc(2026, 12, 3),
        analytes: [
          LabAnalyte(name: 'WBC', valueText: '9', unitText: 'k'),
        ],
        attachmentId: DocumentId('pdf-sync'),
      ),
      writtenAt: DateTime.utc(2026, 12, 11, 10),
    );
    await repoA.deleteLocalDocumentMeta(DocumentId('pdf-sync'));
    await clientA.pushSaludCompleta(HouseholdId('h1'));
    await clientB.pullRemote();
    final lab = (await repoB.labResultsFor(PetId('pet1')))
        .singleWhere((row) => row.id.value == 'lab-sync');
    expect(lab.attachmentMissing, isTrue);
  });

  test('document metadata delete syncs to the other device [REQ-DOC-005]',
      () async {
    await repoA.upsertPetProfile(_pet('Michi'), writtenAt: DateTime.utc(2026, 12, 11, 10));
    await repoB.upsertPetProfile(_pet('Michi'), writtenAt: DateTime.utc(2026, 12, 11, 10));
    final doc = LocalDocument(
      id: DocumentId('doc-sync'),
      petId: PetId('pet1'),
      mimeType: MimeType.pdf,
      path: FilePath('/doc-sync.pdf'),
      size: StorageBytes(4),
      kind: LocalDocKind.petDocument,
    );
    await repoA.saveLocalDocumentMeta(doc, writtenAt: DateTime.utc(2026, 12, 11, 10));
    await repoB.saveLocalDocumentMeta(doc, writtenAt: DateTime.utc(2026, 12, 11, 10));
    await repoA.deleteLocalDocumentMeta(DocumentId('doc-sync'));
    await clientA.pushPrimerProducto(HouseholdId('h1'));
    await clientB.pullRemote();
    expect(await repoB.documentsFor(PetId('pet1')), isEmpty);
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
        if ((row['revision'] as int) > afterRevision) Map<String, Object?>.from(row),
    ];
  }

  @override
  Future<List<CachedPlanTier>> fetchCatalog() async => [
        CachedPlanTier(tier: PlanTier.free, maxSeats: 4),
      ];
}
