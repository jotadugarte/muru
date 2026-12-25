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

/// REQ-CARE / REQ-EXP / REQ-SVC — Drift persistence for Hogar flows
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

  test('[REQ-CARE-001] CareTask + completion round-trip', () async {
    await repo.saveCareTask(
      CareTask(
        id: CareTaskId('t1'),
        petId: PetId('pet1'),
        title: 'Brush',
        scheduleHint: CareTaskScheduleHint('daily'),
      ),
      writtenAt: DateTime.utc(2026, 12, 12, 10),
    );
    await repo.saveCareTaskCompletion(
      CareTaskCompletion(
        id: CareTaskCompletionId('c1'),
        taskId: CareTaskId('t1'),
        petId: PetId('pet1'),
        completedBy: ParticipantId('p1'),
        at: DateTime.utc(2026, 12, 12, 11),
        note: 'done',
      ),
      writtenAt: DateTime.utc(2026, 12, 12, 11),
    );
    final task = (await repo.careTasksFor(PetId('pet1'))).single;
    expect(task.title, 'Brush');
    expect(task.scheduleHint!.value, 'daily');
    final completion =
        (await repo.careTaskCompletionsFor(CareTaskId('t1'))).single;
    expect(completion.completedBy.value, 'p1');
  });

  test('[REQ-EXP-001] Expense + shares round-trip; delete removes shares', () async {
    await repo.saveHouseholdCurrency(
      HouseholdCurrencySetting(householdId: HouseholdId('h1'), currency: 'CRC'),
      writtenAt: DateTime.utc(2026, 12, 12),
    );
    expect((await repo.getHouseholdCurrency(HouseholdId('h1')))!.currency, 'CRC');
    await repo.saveExpense(
      Expense(
        id: ExpenseId('e1'),
        householdId: HouseholdId('h1'),
        principal: MoneyAmount(amount: 100, currency: 'CRC'),
        shares: [
          ExpenseShare(participantId: ParticipantId('p1'), amount: 60),
          ExpenseShare(participantId: ParticipantId('p2'), amount: 40),
        ],
        category: ExpenseCategory('food'),
        recordedBy: ParticipantId('p1'),
        occurredAt: DateTime.utc(2026, 12, 12),
      ),
      writtenAt: DateTime.utc(2026, 12, 12, 12),
    );
    final loaded = (await repo.getExpense(ExpenseId('e1')))!;
    expect(loaded.principal.amount, 100);
    expect(loaded.shares.length, 2);
    await repo.deleteExpense(ExpenseId('e1'));
    expect(await repo.getExpense(ExpenseId('e1')), isNull);
  });

  test('[REQ-SYNC-005] stale expense LWW does not rewrite winning shares', () async {
    await repo.saveHouseholdCurrency(
      HouseholdCurrencySetting(householdId: HouseholdId('h1'), currency: 'CRC'),
      writtenAt: DateTime.utc(2026, 12, 12),
    );
    await repo.saveExpense(
      Expense(
        id: ExpenseId('e-lww'),
        householdId: HouseholdId('h1'),
        principal: MoneyAmount(amount: 100, currency: 'CRC'),
        shares: [
          ExpenseShare(participantId: ParticipantId('p1'), amount: 60),
          ExpenseShare(participantId: ParticipantId('p2'), amount: 40),
        ],
        category: ExpenseCategory('food'),
        recordedBy: ParticipantId('p1'),
        occurredAt: DateTime.utc(2026, 12, 12),
      ),
      writtenAt: DateTime.utc(2026, 12, 12, 12),
    );
    await repo.saveExpense(
      Expense(
        id: ExpenseId('e-lww'),
        householdId: HouseholdId('h1'),
        principal: MoneyAmount(amount: 100, currency: 'CRC'),
        shares: [
          ExpenseShare(participantId: ParticipantId('p1'), amount: 100),
        ],
        category: ExpenseCategory('food'),
        recordedBy: ParticipantId('p1'),
        occurredAt: DateTime.utc(2026, 12, 12),
      ),
      writtenAt: DateTime.utc(2026, 12, 12, 10),
    );
    final loaded = (await repo.getExpense(ExpenseId('e-lww')))!;
    expect(loaded.shares.length, 2);
    expect(loaded.shares.map((s) => s.amount).toList(), [60.0, 40.0]);
  });

  test('[REQ-SVC-001] Service contact + appointment round-trip', () async {
    await repo.saveServiceContact(
      ExternalServiceContact(
        id: ServiceContactId('c1'),
        householdId: HouseholdId('h1'),
        name: 'Dr. Ana',
        role: 'vet',
        bookingUrl: OutboundBookingUrl('https://vet.example/book'),
      ),
      writtenAt: DateTime.utc(2026, 12, 12),
    );
    await repo.saveServiceAppointment(
      ServiceAppointment(
        id: ServiceAppointmentId('a1'),
        contactId: ServiceContactId('c1'),
        householdId: HouseholdId('h1'),
        at: DateTime.utc(2026, 12, 20),
        recordedBy: ParticipantId('p1'),
        petId: PetId('pet1'),
        notes: 'checkup',
      ),
      writtenAt: DateTime.utc(2026, 12, 12),
    );
    expect((await repo.getServiceContact(ServiceContactId('c1')))!.name, 'Dr. Ana');
    expect(
      (await repo.getServiceAppointment(ServiceAppointmentId('a1')))!.notes,
      'checkup',
    );
  });
}
