class BankTransaction {
  const BankTransaction({
    required this.id,
    required this.source,
    required this.title,
    required this.amount,
    required this.direction,
    required this.status,
    required this.createdAt,
  });

  final String id;
  final String source;
  final String title;
  final int amount;
  final BankTransactionDirection direction;
  final BankTransactionStatus status;
  final DateTime createdAt;

  factory BankTransaction.fromJson(Map<String, dynamic> json) {
    return BankTransaction(
      id: json['id'] as String? ?? '',
      source: json['source'] as String? ?? 'Bank',
      title: json['title'] as String? ?? 'Transaksi',
      amount: json['amount'] as int? ?? 0,
      direction: BankTransactionDirectionX.fromName(
        json['direction'] as String?,
      ),
      status: BankTransactionStatusX.fromName(json['status'] as String?),
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  factory BankTransaction.fromPlatform(Map<Object?, Object?> map) {
    final createdAtMillis = map['createdAtMillis'];
    final createdAt = createdAtMillis is int
        ? DateTime.fromMillisecondsSinceEpoch(createdAtMillis)
        : DateTime.now();

    return BankTransaction(
      id: map['id'] as String? ?? createdAt.microsecondsSinceEpoch.toString(),
      source: map['source'] as String? ?? 'Bank',
      title: map['title'] as String? ?? 'Transaksi',
      amount: map['amount'] as int? ?? 0,
      direction: BankTransactionDirectionX.fromName(
        map['direction'] as String?,
      ),
      status: BankTransactionStatus.applied,
      createdAt: createdAt,
    );
  }

  BankTransaction copyWith({
    String? id,
    String? source,
    String? title,
    int? amount,
    BankTransactionDirection? direction,
    BankTransactionStatus? status,
    DateTime? createdAt,
  }) {
    return BankTransaction(
      id: id ?? this.id,
      source: source ?? this.source,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      direction: direction ?? this.direction,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'source': source,
      'title': title,
      'amount': amount,
      'direction': direction.name,
      'status': status.name,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}

enum BankTransactionDirection { income, expense }

enum BankTransactionStatus { applied, ignored }

extension BankTransactionDirectionX on BankTransactionDirection {
  static BankTransactionDirection fromName(String? name) {
    return BankTransactionDirection.values.firstWhere(
      (item) => item.name == name,
      orElse: () => BankTransactionDirection.expense,
    );
  }
}

extension BankTransactionStatusX on BankTransactionStatus {
  static BankTransactionStatus fromName(String? name) {
    return BankTransactionStatus.values.firstWhere(
      (item) => item.name == name,
      orElse: () => BankTransactionStatus.applied,
    );
  }
}
