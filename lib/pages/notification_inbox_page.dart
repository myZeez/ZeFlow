import 'package:flutter/material.dart';

import '../core/colors.dart';
import '../core/liquid_glass.dart';
import '../core/text_styles.dart';
import '../models/bank_transaction.dart';
import '../utils/formatters.dart';
import '../widgets/common_widgets.dart';

class NotificationInboxPage extends StatelessWidget {
  const NotificationInboxPage({
    super.key,
    required this.transactions,
    required this.onMarkIncome,
    required this.onMarkExpense,
    required this.onIgnore,
    required this.onRefresh,
    required this.onOpenSettings,
  });

  final List<BankTransaction> transactions;
  final ValueChanged<BankTransaction> onMarkIncome;
  final ValueChanged<BankTransaction> onMarkExpense;
  final ValueChanged<BankTransaction> onIgnore;
  final VoidCallback onRefresh;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final appliedCount = transactions
        .where((item) => item.status == BankTransactionStatus.applied)
        .length;
    Widget reveal(
      int order,
      Widget child, {
      Offset offset = const Offset(0, 18),
    }) {
      return LiquidReveal(order: order, offset: offset, child: child);
    }

    return SafeArea(
      child: FadingScrollView(
        topFade: 110,
        bottomFade: 96,
        padding: const EdgeInsets.fromLTRB(24, 34, 24, 104),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            reveal(
              0,
              Row(
                children: [
                  Expanded(child: Text('Notifikasi', style: AppText.title)),
                  IconCircle(icon: Icons.refresh_rounded, onTap: onRefresh),
                  const SizedBox(width: 10),
                  IconCircle(
                    icon: Icons.settings_rounded,
                    onTap: onOpenSettings,
                  ),
                ],
              ),
              offset: const Offset(0, -10),
            ),
            const SizedBox(height: 22),
            reveal(
              1,
              _NotificationSummary(
                total: transactions.length,
                applied: appliedCount,
              ),
            ),
            const SizedBox(height: 20),
            if (transactions.isEmpty)
              reveal(
                2,
                const EmptyState(
                  text: 'Belum ada notifikasi transaksi terbaca',
                ),
              )
            else
              for (var i = 0; i < transactions.length; i++) ...[
                reveal(
                  2 + i,
                  _NotificationDecisionTile(
                    transaction: transactions[i],
                    onMarkIncome: () => onMarkIncome(transactions[i]),
                    onMarkExpense: () => onMarkExpense(transactions[i]),
                    onIgnore: () => onIgnore(transactions[i]),
                  ),
                ),
                const SizedBox(height: 12),
              ],
          ],
        ),
      ),
    );
  }
}

class _NotificationSummary extends StatelessWidget {
  const _NotificationSummary({required this.total, required this.applied});

  final int total;
  final int applied;

  @override
  Widget build(BuildContext context) {
    return GlassSurface(
      width: double.infinity,
      radius: 10,
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          _SummaryPill(label: 'Terbaca', value: total),
          const SizedBox(width: 10),
          _SummaryPill(label: 'Dipakai', value: applied),
        ],
      ),
    );
  }
}

class _SummaryPill extends StatelessWidget {
  const _SummaryPill({required this.label, required this.value});

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppText.micro),
          const SizedBox(height: 6),
          Text(
            value.toString(),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _NotificationDecisionTile extends StatelessWidget {
  const _NotificationDecisionTile({
    required this.transaction,
    required this.onMarkIncome,
    required this.onMarkExpense,
    required this.onIgnore,
  });

  final BankTransaction transaction;
  final VoidCallback onMarkIncome;
  final VoidCallback onMarkExpense;
  final VoidCallback onIgnore;

  @override
  Widget build(BuildContext context) {
    final isIncome = transaction.direction == BankTransactionDirection.income;
    final isApplied = transaction.status == BankTransactionStatus.applied;
    final amountPrefix = isIncome ? '+' : '-';
    final statusText = isApplied ? 'Masuk data' : 'Dibatalkan';
    final icon = isIncome
        ? Icons.call_received_rounded
        : Icons.call_made_rounded;

    return GlassSurface(
      width: double.infinity,
      radius: 10,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: isIncome ? AppColors.green : AppColors.cardLight,
                  borderRadius: BorderRadius.circular(8),
                  border: isIncome ? null : Border.all(color: AppColors.stroke),
                ),
                child: Icon(icon, color: Colors.white, size: 26),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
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
                      '${transaction.source} • ${shortDateTime(transaction.createdAt)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.micro,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '$amountPrefix${formatRupiah(transaction.amount)}',
                    style: AppText.amountMedium.copyWith(
                      color: isIncome ? AppColors.green : Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              _StatusChip(text: statusText, active: isApplied),
            ],
          ),
          const SizedBox(height: 14),
          LiquidGlassButtonRow(
            radius: 8,
            itemHeight: 42,
            children: [
              _TinyDecisionButton(
                text: 'Masuk',
                icon: Icons.add_rounded,
                selected: isApplied && isIncome,
                onPressed: onMarkIncome,
              ),
              _TinyDecisionButton(
                text: 'Keluar',
                icon: Icons.remove_rounded,
                selected: isApplied && !isIncome,
                onPressed: onMarkExpense,
              ),
              _TinyDecisionButton(
                text: 'Batal',
                icon: Icons.close_rounded,
                selected: !isApplied,
                onPressed: onIgnore,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.text, required this.active});

  final String text;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: active ? AppColors.green : AppColors.cardLight,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: active ? AppColors.background : Colors.white70,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _TinyDecisionButton extends StatelessWidget {
  const _TinyDecisionButton({
    required this.text,
    required this.icon,
    required this.selected,
    required this.onPressed,
  });

  final String text;
  final IconData icon;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final liquid = StyleScope.liquidGlassOf(context);

    if (liquid) {
      final color = selected ? AppColors.green : Colors.white;
      return GestureDetector(
        onTap: onPressed,
        behavior: HitTestBehavior.opaque,
        child: SizedBox.expand(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 15, color: color),
              const SizedBox(width: 4),
              Text(
                text,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return FilledButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 17),
      label: FittedBox(fit: BoxFit.scaleDown, child: Text(text)),
      style: FilledButton.styleFrom(
        backgroundColor: selected ? Colors.white : AppColors.cardLight,
        foregroundColor: selected ? AppColors.background : Colors.white,
        minimumSize: const Size(0, 42),
        padding: const EdgeInsets.symmetric(horizontal: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
      ),
    );
  }
}
