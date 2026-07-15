/// A single checkable line inside an [AllocationGroup] — e.g. "Minggu 1" with
/// its own amount. Checking it deducts [amount] from the main balance and spawns
/// an expense; the created expense's id is kept in [expenseId] so unchecking can
/// reverse it.
class AllocationItem {
  const AllocationItem({
    required this.id,
    required this.label,
    required this.amount,
    this.done = false,
    this.expenseId,
    this.doneAt,
    this.actualAmount,
  });

  final String id;
  final String label;

  /// Planned/budgeted amount for this item (what's shown & edited in the
  /// plan). Stays fixed regardless of what's actually spent.
  final int amount;
  final bool done;

  /// Id of the [Expense] created when this item was checked (null when not
  /// done). Used to remove that expense — and refund the balance — on uncheck.
  final String? expenseId;
  final DateTime? doneAt;

  /// The real amount confirmed at check-time, which may differ from [amount]
  /// (e.g. planned Rp30.000 but actually only Rp25.000 was spent). This is what
  /// gets deducted from the balance and logged as an expense — falls back to
  /// [amount] when null (not yet checked, or checked before this field existed).
  final int? actualAmount;

  /// The amount actually deducted from the balance while this item is checked.
  /// Meaningless once unchecked.
  int get spentAmount => actualAmount ?? amount;

  AllocationItem copyWith({
    String? id,
    String? label,
    int? amount,
    bool? done,
    String? expenseId,
    DateTime? doneAt,
    int? actualAmount,
    bool clearLink = false,
  }) {
    return AllocationItem(
      id: id ?? this.id,
      label: label ?? this.label,
      amount: amount ?? this.amount,
      done: done ?? this.done,
      expenseId: clearLink ? null : (expenseId ?? this.expenseId),
      doneAt: clearLink ? null : (doneAt ?? this.doneAt),
      actualAmount: clearLink ? null : (actualAmount ?? this.actualAmount),
    );
  }

  factory AllocationItem.fromJson(Map<String, dynamic> json) {
    return AllocationItem(
      id: json['id'] as String? ?? '',
      label: json['label'] as String? ?? '',
      amount: json['amount'] as int? ?? 0,
      done: json['done'] as bool? ?? false,
      expenseId: json['expenseId'] as String?,
      doneAt: DateTime.tryParse(json['doneAt'] as String? ?? ''),
      actualAmount: json['actualAmount'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'label': label,
      'amount': amount,
      'done': done,
      'expenseId': expenseId,
      'doneAt': doneAt?.toIso8601String(),
      'actualAmount': actualAmount,
    };
  }
}

/// A plan (envelope) that groups one or more [AllocationItem]s — e.g. "Laundry"
/// with weekly items, or "Servis Motor" with a single item.
class AllocationGroup {
  const AllocationGroup({
    required this.id,
    required this.title,
    required this.items,
  });

  final String id;
  final String title;
  final List<AllocationItem> items;

  int get total => items.fold(0, (sum, item) => sum + item.amount);

  int get doneTotal => items
      .where((item) => item.done)
      .fold(0, (sum, item) => sum + item.spentAmount);

  int get remainingTotal => total - doneTotal;

  int get doneCount => items.where((item) => item.done).length;

  bool get allDone => items.isNotEmpty && items.every((item) => item.done);

  AllocationGroup copyWith({
    String? id,
    String? title,
    List<AllocationItem>? items,
  }) {
    return AllocationGroup(
      id: id ?? this.id,
      title: title ?? this.title,
      items: items ?? this.items,
    );
  }

  factory AllocationGroup.fromJson(Map<String, dynamic> json) {
    return AllocationGroup(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      items: (json['items'] as List<dynamic>? ?? const [])
          .map((item) => AllocationItem.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'items': items.map((item) => item.toJson()).toList(),
    };
  }
}
