import 'package:muru_domain/muru_domain.dart';
import 'package:test/test.dart';

PetProfile _pet({required String id, required bool archived}) => PetProfile(
      id: PetId(id),
      householdId: HouseholdId('h1'),
      species: SpeciesCode('dog'),
      name: 'Rex',
      physique: '',
      ageLabel: '',
      personality: '',
      likes: '',
      fears: '',
      treatsToysFood: '',
      careInstructions: '',
      medicalNotes: '',
      photo: PhotoRef(''),
      archived: archived,
    );

/// REQ-EXP-001 / REQ-EXP-002 / REQ-EXP-003
void main() {
  group('Expense core [REQ-EXP-001][REQ-EXP-002][REQ-EXP-003]', () {
    test('[REQ-EXP-001] currency required before first expense; single currency enforced', () {
      final book = ExpenseBook();
      final expense = Expense(
        id: ExpenseId('e1'),
        householdId: HouseholdId('h1'),
        principal: MoneyAmount(amount: 10, currency: 'CRC'),
        shares: [
          ExpenseShare(participantId: ParticipantId('p1'), amount: 10),
        ],
        category: ExpenseCategory('food'),
        recordedBy: ParticipantId('p1'),
        occurredAt: DateTime.utc(2026, 12, 12),
      );
      expect(() => book.add(expense), throwsA(isA<HouseholdCurrencyRequiredException>()));
      book.setCurrency(
        HouseholdCurrencySetting(householdId: HouseholdId('h1'), currency: 'CRC'),
      );
      book.add(expense);
      expect(
        () => book.add(
          Expense(
            id: ExpenseId('e2'),
            householdId: HouseholdId('h1'),
            principal: MoneyAmount(amount: 5, currency: 'USD'),
            shares: [
              ExpenseShare(participantId: ParticipantId('p1'), amount: 5),
            ],
            category: ExpenseCategory('vet'),
            recordedBy: ParticipantId('p1'),
            occurredAt: DateTime.utc(2026, 12, 12),
          ),
        ),
        throwsA(isA<ExpenseCurrencyMismatchException>()),
      );
    });

    test('[REQ-EXP-001] shares must sum to principal; total counts principal once', () {
      expect(
        () => Expense(
          id: ExpenseId('bad'),
          householdId: HouseholdId('h1'),
          principal: MoneyAmount(amount: 100, currency: 'CRC'),
          shares: [
            ExpenseShare(participantId: ParticipantId('p1'), amount: 40),
            ExpenseShare(participantId: ParticipantId('p2'), amount: 40),
          ],
          category: ExpenseCategory('food'),
          recordedBy: ParticipantId('p1'),
          occurredAt: DateTime.utc(2026, 12, 12),
        ),
        throwsA(isA<ExpenseShareSumException>()),
      );
      final book = ExpenseBook()
        ..setCurrency(
          HouseholdCurrencySetting(householdId: HouseholdId('h1'), currency: 'CRC'),
        );
      book.add(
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
      );
      expect(book.householdTotal(), 100);
    });

    test('[REQ-EXP-001] seed + custom categories; no recurrence required', () {
      final catalog = ExpenseCategoryCatalog();
      expect(catalog.isSeed('food'), isTrue);
      catalog.addCustom('boarding');
      expect(catalog.contains('boarding'), isTrue);
      final expense = Expense(
        id: ExpenseId('e1'),
        householdId: HouseholdId('h1'),
        principal: MoneyAmount(amount: 1, currency: 'CRC'),
        shares: [
          ExpenseShare(participantId: ParticipantId('p1'), amount: 1),
        ],
        category: ExpenseCategory('boarding', custom: true),
        recordedBy: ParticipantId('p1'),
        occurredAt: DateTime.utc(2026, 12, 12),
      );
      expect(expense.category.custom, isTrue);
    });

    test('[REQ-EXP-001] archived pet rejects pet-linked expense writes', () {
      final roster =
          PetRoster(householdId: HouseholdId('h1'), maxActivePets: 2);
      roster.addActive(_pet(id: 'a', archived: false));
      roster.archive(petId: PetId('a'), actor: ParticipantId('p1'));
      final gate = ExpenseWriteGate(roster: roster);
      expect(
        () => gate.assertWritable(
          petId: PetId('a'),
          actor: ParticipantId('p1'),
        ),
        throwsA(isA<ArchivedPetHogarWriteException>()),
      );
      expect(
        () => gate.assertWritable(petId: null, actor: ParticipantId('p1')),
        returnsNormally,
      );
    });
  });
}
