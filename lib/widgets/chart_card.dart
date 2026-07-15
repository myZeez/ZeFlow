import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/colors.dart';
import '../core/liquid_glass.dart';
import '../models/expense.dart';
import '../models/zeflow_data.dart';
import '../utils/date_helpers.dart';
import '../utils/formatters.dart';

class ChartCard extends StatelessWidget {
  const ChartCard({
    super.key,
    required this.monthKey,
    required this.expenses,
    required this.selectedWeek,
    required this.onWeekChanged,
  });

  final String monthKey;
  final List<Expense> expenses;
  final int selectedWeek;
  final ValueChanged<int> onWeekChanged;

  @override
  Widget build(BuildContext context) {
    final weekCount = weeksInMonth(monthKey);
    final labels = List<int>.generate(weekCount, (index) => index + 1);

    return GlassSurface(
      width: double.infinity,
      radius: 16,
      padding: const EdgeInsets.fromLTRB(24, 18, 24, 22),
      child: Column(
        children: [
          SizedBox(
            height: 36,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: labels.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final week = labels[index];
                final selected = week == selectedWeek;
                return GestureDetector(
                  onTap: () => onWeekChanged(week),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    width: 104,
                    height: 36,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: selected
                          ? AppColors.green
                          : Colors.white.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'Minggu $week',
                      maxLines: 1,
                      overflow: TextOverflow.fade,
                      softWrap: false,
                      style: TextStyle(
                        color: selected ? AppColors.background : Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 26),
          SizedBox(
            height: 220,
            child: CustomPaint(
              painter: _SpendingChartPainter(
                values: weeklyExpenseValues(
                  expenses,
                  monthKey: monthKey,
                  week: selectedWeek,
                ),
              ),
              child: const SizedBox.expand(),
            ),
          ),
        ],
      ),
    );
  }
}

class _SpendingChartPainter extends CustomPainter {
  _SpendingChartPainter({required this.values});

  final List<double> values;
  final List<String> days = const [
    'Sen',
    'Sel',
    'Rab',
    'Kam',
    'Jum',
    'Sab',
    'Min',
  ];

  @override
  void paint(Canvas canvas, Size size) {
    const double left = 30;
    const double right = 10;
    const double top = 6;
    const double bottom = 28;
    final Rect plot = Rect.fromLTRB(
      left,
      top,
      size.width - right,
      size.height - bottom,
    );
    final double maxValue = math.max(200, values.fold<double>(0, math.max));
    final Paint gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.07)
      ..strokeWidth = 1;
    final TextPainter painter = TextPainter(textDirection: TextDirection.ltr);

    for (int i = 0; i <= 4; i++) {
      final double y = plot.bottom - (plot.height * i / 4);
      canvas.drawLine(Offset(plot.left, y), Offset(plot.right, y), gridPaint);
      painter.text = TextSpan(
        text: compactNumber((maxValue * i / 4).round()),
        style: const TextStyle(color: Colors.white54, fontSize: 12),
      );
      painter.layout();
      painter.paint(canvas, Offset(0, y - painter.height / 2));
    }

    final Path path = Path();
    for (int i = 0; i < values.length; i++) {
      final double x = plot.left + (plot.width * i / (values.length - 1));
      final double y = plot.bottom - (plot.height * values[i] / maxValue);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }

      painter.text = TextSpan(
        text: days[i],
        style: const TextStyle(color: Colors.white54, fontSize: 12),
      );
      painter.layout();
      painter.paint(canvas, Offset(x - painter.width / 2, plot.bottom + 8));
    }

    canvas.drawPath(
      path,
      Paint()
        ..color = AppColors.violet
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke,
    );

    final Paint pointPaint = Paint()..color = Colors.white;
    final Paint pointFill = Paint()..color = AppColors.violet;
    for (int i = 0; i < values.length; i++) {
      final double x = plot.left + (plot.width * i / (values.length - 1));
      final double y = plot.bottom - (plot.height * values[i] / maxValue);
      canvas.drawCircle(Offset(x, y), 4, pointPaint);
      canvas.drawCircle(Offset(x, y), 2.4, pointFill);
    }
  }

  @override
  bool shouldRepaint(covariant _SpendingChartPainter oldDelegate) {
    return oldDelegate.values != values;
  }
}

class HistoryMonthButton extends StatelessWidget {
  const HistoryMonthButton({
    super.key,
    required this.selectedMonthKey,
    required this.records,
    required this.onChanged,
  });

  final String selectedMonthKey;
  final List<MonthlyRecord> records;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      color: AppColors.card,
      initialValue: selectedMonthKey,
      onSelected: onChanged,
      itemBuilder: (_) => [
        for (final record in records)
          PopupMenuItem(
            value: record.monthKey,
            child: Text(monthLabel(record.monthKey)),
          ),
      ],
      child: GlassSurface(
        radius: 22,
        color: AppColors.cardSoft,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              monthLabel(selectedMonthKey),
              style: const TextStyle(fontSize: 12, color: Colors.white),
            ),
            const SizedBox(width: 6),
            const Icon(Icons.keyboard_arrow_down_rounded, size: 17),
          ],
        ),
      ),
    );
  }
}

class HistoryWarningBadge extends StatelessWidget {
  const HistoryWarningBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return GlassSurface(
      radius: 8,
      color: AppColors.cardSoft,
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.warning_amber_rounded, color: AppColors.amber, size: 16),
          SizedBox(width: 5),
          Text(
            'Pengeluaran cukup banyak',
            style: TextStyle(
              color: AppColors.amber,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
