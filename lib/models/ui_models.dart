import 'expense.dart';

class OnboardingResult {
  const OnboardingResult({
    required this.name,
    required this.wallet,
    required this.initialBalance,
    required this.budget,
  });

  final String name;
  final String wallet;
  final int initialBalance;
  final int budget;
}

class SettingsResult {
  const SettingsResult({
    required this.name,
    required this.balanceDelta,
    required this.cashDelta,
    required this.cashBalanceDelta,
    required this.budget,
    required this.weeklyLimit,
    required this.liquidGlassEnabled,
    required this.liquidGlassLevel,
    required this.liquidGlassTransparency,
    required this.allocationEnabled,
    required this.wallets,
    required this.wallet,
  });

  final String name;
  final int balanceDelta;
  final int cashDelta;
  final int cashBalanceDelta;
  final int budget;
  final int weeklyLimit;
  final bool liquidGlassEnabled;
  final int liquidGlassLevel;
  final int liquidGlassTransparency;
  final bool allocationEnabled;
  final List<String> wallets;
  final String wallet;
}

class CashAdjustment {
  const CashAdjustment({required this.cashDelta, required this.balanceDelta});

  static const zero = CashAdjustment(cashDelta: 0, balanceDelta: 0);

  final int cashDelta;
  final int balanceDelta;
}

class CashTransferResult {
  const CashTransferResult({required this.mode, required this.amount});

  final CashMoveMode mode;
  final int amount;
}

enum CashMoveMode { toCash, toBank }

enum BalanceAdjustMode { add, subtract }

enum CashAdjustMode { addFromBalance, returnToBalance, reduceOnly }

extension BalanceAdjustModeX on BalanceAdjustMode {
  int apply(int value) {
    return switch (this) {
      BalanceAdjustMode.add => value,
      BalanceAdjustMode.subtract => -value,
    };
  }
}

class ExpenseSheetResult {
  const ExpenseSheetResult.save(this.expense) : delete = false;

  const ExpenseSheetResult.delete() : expense = null, delete = true;

  final Expense? expense;
  final bool delete;
}
