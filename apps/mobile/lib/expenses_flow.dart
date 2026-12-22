import 'package:flutter/material.dart';
import 'package:muru_data/muru_data.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_mobile/l10n/app_localizations.dart';
import 'package:muru_auth/muru_auth.dart';

/// Non-layout Expenses controller. REQ-EXP-001…003
class ExpensesController {
  ExpensesController({
    required this.repo,
    required this.actor,
  });

  final CimientosRepository repo;
  final ParticipantId actor;
  final ExpenseBook book = ExpenseBook();
  String? status;

  Future<void> ensureHousehold() async {
    final existing = await repo.getHousehold(HouseholdId('h-exp'));
    if (existing == null) {
      await repo.createHouseholdWithOwner(
        userId: UserId('u-exp'),
        email: EmailAddress('exp@muru.app'),
        householdId: HouseholdId('h-exp'),
        participantId: ParticipantId('p-exp'),
      passwordHash: CaregiverPasswordHasher().hash('demo-password'),
    );
    }
    status = 'household-ready';
  }

  Future<void> setCurrency() async {
    final setting = HouseholdCurrencySetting(
      householdId: HouseholdId('h-exp'),
      currency: 'CRC',
    );
    book.setCurrency(setting);
    await repo.saveHouseholdCurrency(
      setting,
      writtenAt: DateTime.utc(2026, 12, 12),
    );
    status = 'currency-set';
  }

  Future<void> saveSharedExpense() async {
    if (book.currencySetting == null) {
      status = 'need-currency';
      return;
    }
    final expense = Expense(
      id: ExpenseId('e-ui-1'),
      householdId: HouseholdId('h-exp'),
      principal: MoneyAmount(amount: 100, currency: 'CRC'),
      shares: [
        ExpenseShare(participantId: ParticipantId('p-exp'), amount: 60),
        ExpenseShare(participantId: ParticipantId('p2'), amount: 40),
      ],
      category: ExpenseCategory('food'),
      recordedBy: actor,
      occurredAt: DateTime.utc(2026, 12, 12),
    );
    book.add(expense);
    await repo.saveExpense(expense, writtenAt: DateTime.utc(2026, 12, 12));
    status = 'expense-saved-total-${book.householdTotal().toInt()}';
  }
}

class ExpensesHome extends StatelessWidget {
  const ExpensesHome({super.key, required this.controller});
  final ExpensesController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.appTitleExpenses)),
      body: ListView(
        children: [
          FilledButton(
            onPressed: () async {
              await controller.ensureHousehold();
              (context as Element).markNeedsBuild();
            },
            child: Text(l10n.openHousehold),
          ),
          FilledButton(
            onPressed: () async {
              await controller.setCurrency();
              (context as Element).markNeedsBuild();
            },
            child: Text(l10n.setHouseholdCurrency),
          ),
          FilledButton(
            onPressed: () async {
              await controller.saveSharedExpense();
              (context as Element).markNeedsBuild();
            },
            child: Text(l10n.saveExpense),
          ),
          if (controller.status != null) Text(controller.status!),
        ],
      ),
    );
  }
}
