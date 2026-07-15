import '../core/liquid_glass.dart';
import '../utils/date_helpers.dart';
import '../utils/formatters.dart';
import 'allocation.dart';
import 'bank_transaction.dart';
import 'expense.dart';

class ZeFlowData {
  const ZeFlowData({
    required this.hasOnboarded,
    required this.name,
    required this.profileImagePath,
    required this.wallet,
    required this.wallets,
    required this.currentMonthKey,
    required this.balancePromptMonthKey,
    required this.monthlyBalance,
    required this.budget,
    required this.weeklyLimit,
    required this.cash,
    required this.liquidGlassEnabled,
    required this.liquidGlassLevel,
    required this.liquidGlassTransparency,
    required this.allocationEnabled,
    required this.allocations,
    required this.expenses,
    required this.bankTransactions,
    required this.monthlyRecords,
  });

  final bool hasOnboarded;
  final String name;
  final String? profileImagePath;
  final String wallet;
  final List<String> wallets;
  final String currentMonthKey;
  final String balancePromptMonthKey;
  final int monthlyBalance;
  final int budget;
  final int weeklyLimit;
  final int cash;
  final bool liquidGlassEnabled;
  final int liquidGlassLevel;
  final int liquidGlassTransparency;
  final bool allocationEnabled;
  final List<AllocationGroup> allocations;
  final List<Expense> expenses;
  final List<BankTransaction> bankTransactions;
  final List<MonthlyRecord> monthlyRecords;

  int get spent => expenses.fold(0, (total, item) => total + item.amount);

  int get bankSpent => expenses
      .where((item) => item.source == ExpenseSource.bank)
      .fold(0, (total, item) => total + item.amount);

  int get balance => monthlyBalance - bankSpent;

  static ZeFlowData initial() {
    return ZeFlowData(
      hasOnboarded: false,
      name: '',
      profileImagePath: null,
      wallet: 'Wallet Utama',
      wallets: const ['Wallet Utama'],
      currentMonthKey: makeMonthKey(DateTime.now()),
      balancePromptMonthKey: '',
      monthlyBalance: 0,
      budget: 0,
      weeklyLimit: 500000,
      cash: 0,
      liquidGlassEnabled: false,
      liquidGlassLevel: defaultLiquidGlassLevel,
      liquidGlassTransparency: defaultLiquidGlassTransparency,
      allocationEnabled: false,
      allocations: const [],
      expenses: const [],
      bankTransactions: const [],
      monthlyRecords: const [],
    );
  }

  ZeFlowData rolloverIfNeeded(DateTime now) {
    final nextMonthKey = makeMonthKey(now);
    if (!hasOnboarded || currentMonthKey == nextMonthKey) {
      return this;
    }

    final shouldArchive =
        monthlyBalance != 0 || budget != 0 || cash != 0 || expenses.isNotEmpty;
    final alreadyArchived = monthlyRecords.any(
      (record) => record.monthKey == currentMonthKey,
    );
    final records = [
      ...monthlyRecords,
      if (shouldArchive && !alreadyArchived) MonthlyRecord.fromCurrent(this),
    ];

    return copyWith(
      currentMonthKey: nextMonthKey,
      balancePromptMonthKey: '',
      monthlyBalance: 0,
      cash: 0,
      expenses: const [],
      monthlyRecords: records,
    );
  }

  ZeFlowData copyWith({
    bool? hasOnboarded,
    String? name,
    String? profileImagePath,
    String? wallet,
    List<String>? wallets,
    String? currentMonthKey,
    String? balancePromptMonthKey,
    int? monthlyBalance,
    int? budget,
    int? weeklyLimit,
    int? cash,
    bool? liquidGlassEnabled,
    int? liquidGlassLevel,
    int? liquidGlassTransparency,
    bool? allocationEnabled,
    List<AllocationGroup>? allocations,
    List<Expense>? expenses,
    List<BankTransaction>? bankTransactions,
    List<MonthlyRecord>? monthlyRecords,
  }) {
    return ZeFlowData(
      hasOnboarded: hasOnboarded ?? this.hasOnboarded,
      name: name ?? this.name,
      profileImagePath: profileImagePath ?? this.profileImagePath,
      wallet: wallet ?? this.wallet,
      wallets: wallets ?? this.wallets,
      currentMonthKey: currentMonthKey ?? this.currentMonthKey,
      balancePromptMonthKey:
          balancePromptMonthKey ?? this.balancePromptMonthKey,
      monthlyBalance: monthlyBalance ?? this.monthlyBalance,
      budget: budget ?? this.budget,
      weeklyLimit: weeklyLimit ?? this.weeklyLimit,
      cash: cash ?? this.cash,
      liquidGlassEnabled: liquidGlassEnabled ?? this.liquidGlassEnabled,
      liquidGlassLevel: sanitizeLiquidGlassLevel(
        liquidGlassLevel ?? this.liquidGlassLevel,
      ),
      liquidGlassTransparency: sanitizeLiquidGlassTransparency(
        liquidGlassTransparency ?? this.liquidGlassTransparency,
      ),
      allocationEnabled: allocationEnabled ?? this.allocationEnabled,
      allocations: allocations ?? this.allocations,
      expenses: expenses ?? this.expenses,
      bankTransactions: bankTransactions ?? this.bankTransactions,
      monthlyRecords: monthlyRecords ?? this.monthlyRecords,
    );
  }

  factory ZeFlowData.fromJson(Map<String, dynamic> json) {
    return ZeFlowData(
      hasOnboarded: json['hasOnboarded'] as bool? ?? false,
      name: json['name'] as String? ?? '',
      profileImagePath: json['profileImagePath'] as String?,
      wallet: json['wallet'] as String? ?? 'Wallet Utama',
      wallets: (json['wallets'] as List<dynamic>? ?? const ['Wallet Utama'])
          .cast<String>(),
      currentMonthKey:
          json['currentMonthKey'] as String? ?? makeMonthKey(DateTime.now()),
      balancePromptMonthKey:
          json['balancePromptMonthKey'] as String? ??
          json['currentMonthKey'] as String? ??
          makeMonthKey(DateTime.now()),
      monthlyBalance: json['monthlyBalance'] as int? ?? 0,
      budget: json['budget'] as int? ?? 0,
      weeklyLimit:
          json['weeklyLimit'] as int? ??
          defaultWeeklyLimit(json['budget'] as int? ?? 0),
      cash: json['cash'] as int? ?? 0,
      liquidGlassEnabled: json['liquidGlassEnabled'] as bool? ?? false,
      liquidGlassLevel: sanitizeLiquidGlassLevel(json['liquidGlassLevel']),
      liquidGlassTransparency: sanitizeLiquidGlassTransparency(
        json['liquidGlassTransparency'],
      ),
      allocationEnabled: json['allocationEnabled'] as bool? ?? false,
      allocations: (json['allocations'] as List<dynamic>? ?? const [])
          .map((item) => AllocationGroup.fromJson(item as Map<String, dynamic>))
          .toList(),
      expenses: (json['expenses'] as List<dynamic>? ?? const [])
          .map((item) => Expense.fromJson(item as Map<String, dynamic>))
          .toList(),
      bankTransactions: (json['bankTransactions'] as List<dynamic>? ?? const [])
          .map((item) => BankTransaction.fromJson(item as Map<String, dynamic>))
          .toList(),
      monthlyRecords: (json['monthlyRecords'] as List<dynamic>? ?? const [])
          .map((item) => MonthlyRecord.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'hasOnboarded': hasOnboarded,
      'name': name,
      'profileImagePath': profileImagePath,
      'wallet': wallet,
      'wallets': wallets,
      'currentMonthKey': currentMonthKey,
      'balancePromptMonthKey': balancePromptMonthKey,
      'monthlyBalance': monthlyBalance,
      'budget': budget,
      'weeklyLimit': weeklyLimit,
      'cash': cash,
      'liquidGlassEnabled': liquidGlassEnabled,
      'liquidGlassLevel': liquidGlassLevel,
      'liquidGlassTransparency': liquidGlassTransparency,
      'allocationEnabled': allocationEnabled,
      'allocations': allocations.map((item) => item.toJson()).toList(),
      'expenses': expenses.map((item) => item.toJson()).toList(),
      'bankTransactions': bankTransactions
          .map((item) => item.toJson())
          .toList(),
      'monthlyRecords': monthlyRecords.map((item) => item.toJson()).toList(),
    };
  }
}

class MonthlyRecord {
  const MonthlyRecord({
    required this.monthKey,
    required this.monthlyBalance,
    required this.budget,
    required this.cash,
    required this.spent,
    required this.closingBalance,
    required this.expenses,
  });

  final String monthKey;
  final int monthlyBalance;
  final int budget;
  final int cash;
  final int spent;
  final int closingBalance;
  final List<Expense> expenses;

  factory MonthlyRecord.fromCurrent(ZeFlowData data) {
    return MonthlyRecord(
      monthKey: data.currentMonthKey,
      monthlyBalance: data.monthlyBalance,
      budget: data.budget,
      cash: data.cash,
      spent: data.spent,
      closingBalance: data.balance,
      expenses: List<Expense>.from(data.expenses),
    );
  }

  factory MonthlyRecord.fromJson(Map<String, dynamic> json) {
    return MonthlyRecord(
      monthKey: json['monthKey'] as String? ?? makeMonthKey(DateTime.now()),
      monthlyBalance: json['monthlyBalance'] as int? ?? 0,
      budget: json['budget'] as int? ?? 0,
      cash: json['cash'] as int? ?? 0,
      spent: json['spent'] as int? ?? 0,
      closingBalance: json['closingBalance'] as int? ?? 0,
      expenses: (json['expenses'] as List<dynamic>? ?? const [])
          .map((item) => Expense.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'monthKey': monthKey,
      'monthlyBalance': monthlyBalance,
      'budget': budget,
      'cash': cash,
      'spent': spent,
      'closingBalance': closingBalance,
      'expenses': expenses.map((item) => item.toJson()).toList(),
    };
  }
}
