import 'package:flutter/material.dart';

import '../core/colors.dart';
import '../core/liquid_glass.dart';
import '../core/text_styles.dart';
import '../models/bank_transaction.dart';
import '../models/expense.dart';
import '../utils/formatters.dart';

class ExpenseTile extends StatelessWidget {
  const ExpenseTile({super.key, required this.expense, this.onTap});

  final Expense expense;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isCash = expense.source == ExpenseSource.cash;

    return GestureDetector(
      onTap: onTap,
      child: GlassSurface(
        height: 76,
        radius: 20,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          children: [
            _IconBadge(
              icon: expense.category.icon,
              gradient: isCash
                  ? const [Color(0xFF9B6DFF), AppColors.violet]
                  : [AppColors.green, AppColors.greenDark],
              glowColor: isCash ? AppColors.violet : AppColors.green,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    expense.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.expenseTitle,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${expense.source.label} · ${shortDateTime(expense.createdAt)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.micro,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '−${formatRupiah(expense.amount)}',
                style: AppText.expenseAmount,
              ),
            ),
            if (onTap != null) ...[
              const SizedBox(width: 8),
              const Icon(
                Icons.chevron_right_rounded,
                color: Colors.white30,
                size: 20,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class BankTransactionTile extends StatelessWidget {
  const BankTransactionTile({super.key, required this.transaction});

  final BankTransaction transaction;

  @override
  Widget build(BuildContext context) {
    final isIncome = transaction.direction == BankTransactionDirection.income;

    return GlassSurface(
      constraints: const BoxConstraints(minHeight: 76),
      radius: 20,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: Row(
        children: [
          _IconBadge(
            icon: isIncome
                ? Icons.call_received_rounded
                : Icons.call_made_rounded,
            gradient: isIncome
                ? [AppColors.green, AppColors.greenDark]
                : [AppColors.cardLight, AppColors.card],
            glowColor: isIncome ? AppColors.green : Colors.transparent,
            bordered: !isIncome,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transaction.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.expenseTitle,
                ),
                const SizedBox(height: 3),
                Text(
                  transaction.source,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.micro,
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '${isIncome ? '+' : '−'}${formatRupiah(transaction.amount)}',
              style: AppText.bankAmount.copyWith(
                color: isIncome ? AppColors.green : Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _IconBadge extends StatelessWidget {
  const _IconBadge({
    required this.icon,
    required this.gradient,
    required this.glowColor,
    this.bordered = false,
  });

  final IconData icon;
  final List<Color> gradient;
  final Color glowColor;
  final bool bordered;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradient,
        ),
        borderRadius: BorderRadius.circular(14),
        border: bordered ? Border.all(color: AppColors.stroke, width: 1) : null,
        boxShadow: glowColor != Colors.transparent
            ? [
                BoxShadow(
                  color: glowColor.withValues(alpha: 0.30),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: Icon(icon, color: Colors.white, size: 24),
    );
  }
}
