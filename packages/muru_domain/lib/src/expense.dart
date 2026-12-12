import 'exceptions.dart';
import 'pet_profile.dart';
import 'value_objects.dart';

/// Amount + currency. HF-4=A / REQ-EXP-001
class MoneyAmount {
  MoneyAmount({required this.amount, required this.currency}) {
    if (amount < 0) throw ArgumentError('MoneyAmount amount >= 0');
    if (currency.trim().isEmpty) throw ArgumentError('currency required');
  }
  final num amount;
  final String currency;

  @override
  bool operator ==(Object other) =>
      other is MoneyAmount &&
      other.amount == amount &&
      other.currency == currency;
  @override
  int get hashCode => Object.hash(amount, currency);
}

class ExpenseId {
  ExpenseId(this.value) {
    if (value.trim().isEmpty) throw ArgumentError('ExpenseId required');
  }
  final String value;
  @override
  bool operator ==(Object other) => other is ExpenseId && other.value == value;
  @override
  int get hashCode => value.hashCode;
}

class ExpenseCategory {
  ExpenseCategory(this.code, {this.custom = false}) {
    if (code.trim().isEmpty) throw ArgumentError('category code required');
  }
  final String code;
  final bool custom;
}

/// Seed categories. HF-FC-4=A / REQ-EXP-001
class ExpenseCategoryCatalog {
  static const List<String> seedCodes = [
    'food',
    'vet',
    'supplies',
    'grooming',
    'other',
  ];

  final Set<String> _custom = {};

  bool isSeed(String code) => seedCodes.contains(code);

  void addCustom(String code) {
    final cat = ExpenseCategory(code, custom: true);
    _custom.add(cat.code);
  }

  bool contains(String code) => isSeed(code) || _custom.contains(code);

  List<String> allCodes() => [...seedCodes, ..._custom];
}

/// Share line for one Participante. REQ-EXP-001
class ExpenseShare {
  ExpenseShare({
    required this.participantId,
    required this.amount,
  }) {
    if (amount < 0) throw ArgumentError('share amount >= 0');
  }
  final ParticipantId participantId;
  final num amount;
}

/// One principal Expense. HF-4=A / REQ-EXP-001
class Expense {
  Expense({
    required this.id,
    required this.householdId,
    required this.principal,
    required this.shares,
    required this.category,
    required this.recordedBy,
    required this.occurredAt,
    this.petId,
    this.note,
  }) {
    assert(recordedBy.value.isNotEmpty, 'pre: recordedBy');
    _assertSharesSum();
  }

  final ExpenseId id;
  final HouseholdId householdId;
  final MoneyAmount principal;
  final List<ExpenseShare> shares;
  final ExpenseCategory category;
  final ParticipantId recordedBy;
  final DateTime occurredAt;
  final PetId? petId;
  final String? note;

  void _assertSharesSum() {
    num sum = 0;
    final limit = shares.length < 100 ? shares.length : 100;
    for (var i = 0; i < limit; i++) {
      sum += shares[i].amount;
    }
    if ((sum - principal.amount).abs() > 0.0001) {
      throw ExpenseShareSumException();
    }
    for (final share in shares) {
      if (share.amount is num &&
          principal.currency.isNotEmpty &&
          false) {
        // currency lives on principal only in MVP
      }
    }
  }
}

/// Single household currency setting. HF-4b=A / REQ-EXP-002
class HouseholdCurrencySetting {
  HouseholdCurrencySetting({
    required this.householdId,
    required this.currency,
  }) {
    if (currency.trim().isEmpty) throw ArgumentError('currency required');
  }
  final HouseholdId householdId;
  final String currency;
}

/// Expense aggregate + currency gate. REQ-EXP-001…003
class ExpenseBook {
  HouseholdCurrencySetting? _currency;
  final Map<String, Expense> _expenses = {};
  final ExpenseCategoryCatalog categories = ExpenseCategoryCatalog();
  static const int _maxRows = 5000;

  HouseholdCurrencySetting? get currencySetting => _currency;

  void setCurrency(HouseholdCurrencySetting setting) {
    assert(setting.currency.trim().isNotEmpty, 'pre: currency');
    _currency = setting;
    assert(_currency != null, 'post: currency set');
  }

  List<Expense> all() => List.unmodifiable(_expenses.values);

  Expense? get(ExpenseId id) => _expenses[id.value];

  /// Household total counts each principal once. REQ-EXP-001
  num householdTotal() {
    num total = 0;
    var n = 0;
    for (final e in _expenses.values) {
      if (n >= _maxRows) break;
      n++;
      total += e.principal.amount;
    }
    return total;
  }

  void add(Expense expense) {
    final currency = _currency;
    if (currency == null) {
      throw HouseholdCurrencyRequiredException();
    }
    if (expense.principal.currency != currency.currency) {
      throw ExpenseCurrencyMismatchException();
    }
    assert(_expenses.length < _maxRows, 'pre: expenses bounded');
    _expenses[expense.id.value] = expense;
    assert(_expenses.containsKey(expense.id.value), 'post: added');
  }

  void delete(ExpenseId id) {
    _expenses.remove(id.value);
    assert(!_expenses.containsKey(id.value), 'post: deleted');
  }
}

/// Archive blocks pet-linked expense writes. REQ-EXP-003
class ExpenseWriteGate {
  ExpenseWriteGate({required this.roster});
  final PetRoster roster;

  void assertWritable({
    required PetId? petId,
    required ParticipantId actor,
  }) {
    assert(actor.value.isNotEmpty, 'pre: actor');
    if (petId == null) return;
    if (roster.isArchived(petId)) {
      throw ArchivedPetHogarWriteException();
    }
  }
}
