import 'package:flutter/material.dart';

import '../core/colors.dart';
import '../core/liquid_glass.dart';
import '../core/text_styles.dart';
import '../utils/formatters.dart';
import 'common_widgets.dart';

class BudgetCard extends StatelessWidget {
  const BudgetCard({
    super.key,
    required this.budget,
    required this.spent,
    required this.onAddExpense,
    required this.onWithdrawCash,
  });

  final int budget;
  final int spent;
  final VoidCallback onAddExpense;
  final VoidCallback onWithdrawCash;

  @override
  Widget build(BuildContext context) {
    final double progress = budget <= 0 ? 0 : (spent / budget).clamp(0.0, 1.0);
    final bool overBudget = progress >= 1.0;
    final liquid = StyleScope.liquidGlassOf(context);

    return GlassSurface(
      width: double.infinity,
      radius: 28,
      bright: true,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 22, 22, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Budget bulan ini', style: AppText.micro),
                      const SizedBox(height: 6),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          formatRupiah(budget),
                          style: AppText.budget,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('Digunakan', style: AppText.micro),
                    const SizedBox(height: 2),
                    Text(
                      formatRupiah(spent),
                      style: overBudget
                          ? AppText.greenSmall.copyWith(color: AppColors.red)
                          : AppText.greenSmall,
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 18),
            _GradientProgressBar(
              progress: progress,
              overBudget: overBudget,
              liquid: liquid,
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: ActionButton(
                    text: 'Tambah Pengeluaran',
                    background: AppColors.green,
                    foreground: AppColors.background,
                    onPressed: onAddExpense,
                    liquidGlass: true,
                  ),
                ),
                const SizedBox(width: 12),
                ActionButton(
                  text: 'Tarik Cash',
                  background: Colors.white,
                  foreground: AppColors.background,
                  onPressed: onWithdrawCash,
                  liquidGlass: true,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _GradientProgressBar extends StatelessWidget {
  const _GradientProgressBar({
    required this.progress,
    required this.overBudget,
    required this.liquid,
  });

  final double progress;
  final bool overBudget;
  final bool liquid;

  @override
  Widget build(BuildContext context) {
    final fillColor = overBudget ? AppColors.red : AppColors.green;
    final fillEnd = overBudget ? AppColors.redDark : AppColors.greenDark;

    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Stack(
        children: [
          // Track
          Container(
            height: 18,
            width: double.infinity,
            decoration: BoxDecoration(
              color: liquid
                  ? Colors.white.withValues(alpha: 0.12)
                  : AppColors.stroke,
            ),
          ),
          // Fill
          FractionallySizedBox(
            widthFactor: progress.clamp(0.0, 1.0),
            child: Container(
              height: 18,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [fillColor, fillEnd],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: fillColor.withValues(alpha: liquid ? 0.55 : 0.28),
                    blurRadius: liquid ? 14 : 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class IncomeExpense extends StatelessWidget {
  const IncomeExpense({super.key, required this.income, required this.spent});

  final int income;
  final int spent;

  @override
  Widget build(BuildContext context) {
    return GlassSurface(
      width: double.infinity,
      radius: 22,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        children: [
          Expanded(
            child: _StatItem(
              label: 'Dana Masuk',
              amount: income,
              icon: Icons.arrow_downward_rounded,
              iconColor: AppColors.green,
            ),
          ),
          Container(
            width: 1,
            height: 48,
            color: Colors.white.withValues(alpha: 0.12),
          ),
          Expanded(
            child: _StatItem(
              label: 'Dana Keluar',
              amount: spent,
              icon: Icons.arrow_upward_rounded,
              iconColor: Colors.white38,
              alignEnd: true,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  const _StatItem({
    required this.label,
    required this.amount,
    required this.icon,
    required this.iconColor,
    this.alignEnd = false,
  });

  final String label;
  final int amount;
  final IconData icon;
  final Color iconColor;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: alignEnd ? 16 : 0,
        right: alignEnd ? 0 : 16,
      ),
      child: Column(
        crossAxisAlignment: alignEnd
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: alignEnd
                ? MainAxisAlignment.end
                : MainAxisAlignment.start,
            children: [
              if (!alignEnd) ...[
                Icon(icon, size: 11, color: iconColor),
                const SizedBox(width: 5),
              ],
              Text(label, style: AppText.micro),
              if (alignEnd) ...[
                const SizedBox(width: 5),
                Icon(icon, size: 11, color: iconColor),
              ],
            ],
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: alignEnd ? Alignment.centerRight : Alignment.centerLeft,
            child: Text(formatRupiah(amount), style: AppText.amountMedium),
          ),
        ],
      ),
    );
  }
}

class CashChip extends StatelessWidget {
  const CashChip({super.key, required this.amount});

  final int amount;

  @override
  Widget build(BuildContext context) {
    final liquid = StyleScope.liquidGlassOf(context);
    return GlassSurface(
      radius: 10,
      color: liquid ? null : AppColors.cardSoft,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.wallet_rounded, color: AppColors.green, size: 14),
          const SizedBox(width: 6),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: 'Cash  ',
                  style: AppText.micro.copyWith(
                    fontSize: 13,
                    color: Colors.white60,
                  ),
                ),
                TextSpan(
                  text: formatRupiah(amount),
                  style: AppText.greenSmall.copyWith(fontSize: 14),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
