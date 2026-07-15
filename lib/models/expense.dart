import 'package:flutter/material.dart';

class Expense {
  const Expense({
    required this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.source,
    required this.createdAt,
    this.sourceTransactionId,
  });

  final String id;
  final String title;
  final int amount;
  final ExpenseCategory category;
  final ExpenseSource source;
  final DateTime createdAt;
  final String? sourceTransactionId;

  factory Expense.fromJson(Map<String, dynamic> json) {
    final createdAt =
        DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now();
    final title = json['title'] as String? ?? 'Pengeluaran';
    final amount = json['amount'] as int? ?? 0;
    final category = ExpenseCategoryX.fromName(json['category'] as String?);
    return Expense(
      id:
          json['id'] as String? ??
          '${createdAt.microsecondsSinceEpoch}-${title.hashCode}-$amount',
      title: title,
      amount: amount,
      category: category,
      source: ExpenseSourceX.fromName(json['source'] as String?),
      createdAt: createdAt,
      sourceTransactionId: json['sourceTransactionId'] as String?,
    );
  }

  Expense copyWith({
    String? id,
    String? title,
    int? amount,
    ExpenseCategory? category,
    ExpenseSource? source,
    DateTime? createdAt,
    String? sourceTransactionId,
  }) {
    return Expense(
      id: id ?? this.id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      source: source ?? this.source,
      createdAt: createdAt ?? this.createdAt,
      sourceTransactionId: sourceTransactionId ?? this.sourceTransactionId,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'amount': amount,
      'category': category.name,
      'source': source.name,
      'createdAt': createdAt.toIso8601String(),
      'sourceTransactionId': sourceTransactionId,
    };
  }
}

enum ExpenseCategory { food, internet, vehicle, parking, other }

enum ExpenseSource { bank, cash }

extension ExpenseSourceX on ExpenseSource {
  static ExpenseSource fromName(String? name) {
    return ExpenseSource.values.firstWhere(
      (item) => item.name == name,
      orElse: () => ExpenseSource.bank,
    );
  }

  IconData get icon {
    return switch (this) {
      ExpenseSource.bank => Icons.account_balance_rounded,
      ExpenseSource.cash => Icons.payments_rounded,
    };
  }

  String get label {
    return switch (this) {
      ExpenseSource.bank => 'Bank',
      ExpenseSource.cash => 'Cash',
    };
  }
}

extension ExpenseCategoryX on ExpenseCategory {
  static ExpenseCategory fromName(String? name) {
    return ExpenseCategory.values.firstWhere(
      (item) => item.name == name,
      orElse: () => ExpenseCategory.other,
    );
  }

  IconData get icon {
    return switch (this) {
      ExpenseCategory.food => Icons.restaurant_rounded,
      ExpenseCategory.internet => Icons.phone_android_rounded,
      ExpenseCategory.vehicle => Icons.motorcycle_rounded,
      ExpenseCategory.parking => Icons.local_parking_rounded,
      ExpenseCategory.other => Icons.wallet_rounded,
    };
  }

  String get label {
    return switch (this) {
      ExpenseCategory.food => 'Makan',
      ExpenseCategory.internet => 'Internet',
      ExpenseCategory.vehicle => 'Transportasi',
      ExpenseCategory.parking => 'Parkir',
      ExpenseCategory.other => 'Lainnya',
    };
  }
}
