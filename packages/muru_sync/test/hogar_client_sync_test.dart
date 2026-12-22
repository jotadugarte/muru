import 'package:drift/drift.dart';
import 'package:muru_data/muru_data.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_sync/muru_sync.dart';
import 'package:muru_sync_contracts/muru_sync_contracts.dart';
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
      photo: PhotoRef('/m.jpg'),
      archived: false,
    );

/// REQ-SYNC-005 — client round-trip for Hogar entities
void main() {
  late MuruDatabase dbA;
  late MuruDatabase dbB;
  late CimientosRepository repoA;
  late CimientosRepository repoB;
  late _SharedFakeSyncApi api;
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
    api = _SharedFakeSyncApi();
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

  test('devices converge on CareTask Expense Service [REQ-SYNC-005]', () async {
    await repoA.upsertPetProfile(_pet(), writtenAt: DateTime.utc(2026, 12, 12));
    await repoA.saveCareTask(
      CareTask(id: CareTaskId('t1'), petId: PetId('pet1'), title: 'Brush'),
      writtenAt: DateTime.utc(2026, 12, 12, 10),
    );
    await repoA.saveCareTaskCompletion(
      CareTaskCompletion(
        id: CareTaskCompletionId('c1'),
        taskId: CareTaskId('t1'),
        petId: PetId('pet1'),
        completedBy: ParticipantId('p1'),
        at: DateTime.utc(2026, 12, 12, 11),
      ),
      writtenAt: DateTime.utc(2026, 12, 12, 11),
    );
    await repoA.saveHouseholdCurrency(
      HouseholdCurrencySetting(householdId: HouseholdId('h1'), currency: 'CRC'),
      writtenAt: DateTime.utc(2026, 12, 12, 9),
    );
    await repoA.saveExpense(
      Expense(
        id: ExpenseId('e1'),
        householdId: HouseholdId('h1'),
        principal: MoneyAmount(amount: 50, currency: 'CRC'),
        shares: [
          ExpenseShare(participantId: ParticipantId('p1'), amount: 50),
        ],
        category: ExpenseCategory('food'),
        recordedBy: ParticipantId('p1'),
        occurredAt: DateTime.utc(2026, 12, 12),
      ),
      writtenAt: DateTime.utc(2026, 12, 12, 12),
    );
    await repoA.saveServiceContact(
      ExternalServiceContact(
        id: ServiceContactId('c1'),
        householdId: HouseholdId('h1'),
        name: 'Dr. Ana',
        role: 'vet',
      ),
      writtenAt: DateTime.utc(2026, 12, 12, 13),
    );
    await repoA.saveServiceAppointment(
      ServiceAppointment(
        id: ServiceAppointmentId('a1'),
        contactId: ServiceContactId('c1'),
        householdId: HouseholdId('h1'),
        at: DateTime.utc(2026, 12, 20),
        recordedBy: ParticipantId('p1'),
      ),
      writtenAt: DateTime.utc(2026, 12, 12, 14),
    );

    await clientA.pushHogar(HouseholdId('h1'));
    await clientB.pullRemote();

    expect((await repoB.careTasksFor(PetId('pet1'))).single.title, 'Brush');
    expect(
      (await repoB.careTaskCompletionsFor(CareTaskId('t1'))).single.completedBy
          .value,
      'p1',
    );
    expect((await repoB.getHouseholdCurrency(HouseholdId('h1')))!.currency, 'CRC');
    final expense = (await repoB.getExpense(ExpenseId('e1')))!;
    expect(expense.principal.amount, 50);
    expect(expense.shares.single.amount, 50);
    expect((await repoB.getServiceContact(ServiceContactId('c1')))!.name, 'Dr. Ana');
    expect(
      SyncEntityTypes.hogarStructured.contains(SyncEntityTypes.expense),
      isTrue,
    );
    expect(
      SyncEntityTypes.neverSyncedBinary.contains('local_document_bytes'),
      isTrue,
    );
  });
}

class _SharedFakeSyncApi implements SyncApi {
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
