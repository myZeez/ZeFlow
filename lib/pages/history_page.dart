import 'package:flutter/material.dart';

import '../core/liquid_glass.dart';
import '../core/text_styles.dart';
import '../models/expense.dart';
import '../models/zeflow_data.dart';
import '../utils/date_helpers.dart';
import '../utils/formatters.dart';
import '../widgets/chart_card.dart';
import '../widgets/common_widgets.dart';
import '../widgets/expense_tile.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({
    super.key,
    required this.selectedMonthKey,
    required this.records,
    required this.record,
    required this.weeklyLimit,
    required this.weeklySpent,
    required this.onMonthChanged,
    required this.onEditExpense,
  });

  final String selectedMonthKey;
  final List<MonthlyRecord> records;
  final MonthlyRecord record;
  final int weeklyLimit;
  final int weeklySpent;
  final ValueChanged<String> onMonthChanged;
  final ValueChanged<Expense>? onEditExpense;

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  late int _selectedWeek;

  @override
  void initState() {
    super.initState();
    _selectedWeek = defaultHistoryWeek(
      widget.record.monthKey,
      widget.record.expenses,
    );
  }

  @override
  void didUpdateWidget(covariant HistoryPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.record.monthKey != widget.record.monthKey ||
        oldWidget.record.expenses != widget.record.expenses) {
      _selectedWeek = defaultHistoryWeek(
        widget.record.monthKey,
        widget.record.expenses,
      );
      return;
    }

    final weekCount = weeksInMonth(widget.record.monthKey);
    if (_selectedWeek > weekCount) {
      _selectedWeek = weekCount;
    }
  }

  @override
  Widget build(BuildContext context) {
    final showWeeklyWarning =
        widget.weeklyLimit > 0 &&
        widget.weeklySpent >= widget.weeklyLimit * 0.8;
    final weekExpenses = expensesForWeek(
      widget.record.expenses,
      monthKey: widget.record.monthKey,
      week: _selectedWeek,
    );
    Widget reveal(
      int order,
      Widget child, {
      Offset offset = const Offset(0, 18),
    }) {
      return LiquidReveal(order: order, offset: offset, child: child);
    }

    return SafeArea(
      // Lazy list: off-screen expense tiles aren't built or painted, so their
      // real-glass shader layers only stay live while visible.
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 34, 24, 132),
        children: [
          reveal(
            0,
            Center(child: Text('Riwayat Pengeluaran', style: AppText.title)),
            offset: const Offset(0, -10),
          ),
          const SizedBox(height: 26),
          reveal(
            1,
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Total Pengeluaran', style: AppText.micro),
                      if (showWeeklyWarning) ...[
                        const SizedBox(height: 8),
                        const HistoryWarningBadge(),
                      ],
                      const SizedBox(height: 8),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          formatRupiah(widget.record.spent),
                          style: AppText.amountLarge,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                HistoryMonthButton(
                  selectedMonthKey: widget.selectedMonthKey,
                  records: widget.records,
                  onChanged: widget.onMonthChanged,
                ),
              ],
            ),
          ),
          const SizedBox(height: 26),
          reveal(
            2,
            ChartCard(
              key: ValueKey(widget.record.monthKey),
              monthKey: widget.record.monthKey,
              expenses: widget.record.expenses,
              selectedWeek: _selectedWeek,
              onWeekChanged: (week) => setState(() => _selectedWeek = week),
            ),
          ),
          const SizedBox(height: 16),
          reveal(
            3,
            Row(
              children: [
                Expanded(
                  child: Text('Minggu $_selectedWeek', style: AppText.section),
                ),
                Text(
                  formatRupiah(
                    weekExpenses.fold<int>(
                      0,
                      (total, expense) => total + expense.amount,
                    ),
                  ),
                  style: AppText.greenSmall,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (weekExpenses.isEmpty)
            reveal(
              4,
              EmptyState(
                text: 'Minggu $_selectedWeek belum ada pengeluaran',
                icon: Icons.receipt_long_rounded,
              ),
            )
          else
            for (var i = 0; i < weekExpenses.length; i++) ...[
              reveal(
                4 + i,
                ExpenseTile(
                  expense: weekExpenses[i],
                  onTap: widget.onEditExpense == null
                      ? null
                      : () => widget.onEditExpense!(weekExpenses[i]),
                ),
              ),
              const SizedBox(height: 10),
            ],
        ],
      ),
    );
  }
}
