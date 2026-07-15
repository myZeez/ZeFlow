import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/colors.dart';
import '../core/liquid_glass.dart';
import '../core/text_styles.dart';
import '../models/allocation.dart';
import '../models/bank_transaction.dart';
import '../models/expense.dart';
import '../utils/formatters.dart';
import '../widgets/budget_card.dart';
import '../widgets/common_widgets.dart';
import '../widgets/expense_tile.dart';
import '../widgets/profile_cluster.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({
    super.key,
    required this.profileImagePath,
    required this.balance,
    required this.income,
    required this.spent,
    required this.budget,
    required this.cash,
    required this.expenses,
    required this.bankTransactions,
    required this.allocationEnabled,
    required this.allocations,
    required this.showCashToast,
    required this.onOpenNotifications,
    required this.onOpenSettings,
    required this.onAddExpense,
    required this.onEditExpense,
    required this.onWithdrawCash,
    required this.onSeeAll,
    required this.onOpenAllocation,
  });

  final String? profileImagePath;
  final int balance;
  final int income;
  final int spent;
  final int budget;
  final int cash;
  final List<Expense> expenses;
  final List<BankTransaction> bankTransactions;
  final bool allocationEnabled;
  final List<AllocationGroup> allocations;
  final bool showCashToast;
  final VoidCallback onOpenNotifications;
  final VoidCallback onOpenSettings;
  final VoidCallback onAddExpense;
  final ValueChanged<Expense> onEditExpense;
  final VoidCallback onWithdrawCash;
  final VoidCallback onSeeAll;
  final VoidCallback onOpenAllocation;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final profileClusterSize = math.min(screenWidth * 0.74, 330.0);
    Widget reveal(
      int order,
      Widget child, {
      Offset offset = const Offset(0, 18),
    }) {
      return LiquidReveal(order: order, offset: offset, child: child);
    }

    return Stack(
      children: [
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(0, 0, 24, 0),
            child: Transform.translate(
              offset: Offset(
                56 - profileClusterSize / 2,
                50 - profileClusterSize / 2,
              ),
              child: Opacity(
                opacity: 0.78,
                child: ProfileCluster(
                  size: profileClusterSize,
                  avatarScale: 0.22,
                  imagePath: profileImagePath,
                ),
              ),
            ),
          ),
        ),
        SafeArea(
          child: FadingScrollView(
            topFade: 190,
            bottomFade: 150,
            padding: const EdgeInsets.fromLTRB(24, 128, 24, 132),
            children: [
              reveal(
                0,
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Saldo Anda', style: AppText.label),
                    const SizedBox(height: 6),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: _HeroBalance(balance: balance),
                    ),
                    if (cash > 0) ...[
                      const SizedBox(height: 10),
                      CashChip(amount: cash),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 32),
              reveal(1, IncomeExpense(income: income, spent: spent)),
              const SizedBox(height: 34),
              reveal(
                2,
                BudgetCard(
                  budget: budget,
                  spent: spent,
                  onAddExpense: onAddExpense,
                  onWithdrawCash: onWithdrawCash,
                ),
              ),
              if (allocationEnabled) ...[
                const SizedBox(height: 18),
                reveal(
                  3,
                  _AllocationCard(
                    allocations: allocations,
                    onTap: onOpenAllocation,
                  ),
                ),
              ],
              const SizedBox(height: 36),
              reveal(
                3,
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Riwayat Pengeluaran', style: AppText.section),
                    GlassSurface(
                      radius: 12,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      child: GestureDetector(
                        onTap: onSeeAll,
                        child: const Text(
                          'Lihat Semua',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              if (expenses.isEmpty)
                reveal(
                  4,
                  const EmptyState(
                    text: 'Belum ada pengeluaran bulan ini',
                    icon: Icons.receipt_long_rounded,
                  ),
                )
              else
                for (var i = 0; i < expenses.length; i++) ...[
                  reveal(
                    4 + i,
                    ExpenseTile(
                      expense: expenses[i],
                      onTap: () => onEditExpense(expenses[i]),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
              if (bankTransactions.isNotEmpty) ...[
                const SizedBox(height: 24),
                reveal(7, Text('Transaksi Terbaca', style: AppText.section)),
                const SizedBox(height: 14),
                for (var i = 0; i < bankTransactions.length; i++) ...[
                  reveal(
                    8 + i,
                    BankTransactionTile(transaction: bankTransactions[i]),
                  ),
                  const SizedBox(height: 10),
                ],
              ],
            ],
          ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(0, 0, 24, 0),
            child: Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.only(top: 20),
                child: reveal(
                  1,
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconCircle(
                        icon: Icons.notifications_rounded,
                        onTap: onOpenNotifications,
                      ),
                      const SizedBox(width: 10),
                      IconCircle(
                        icon: Icons.settings_rounded,
                        onTap: onOpenSettings,
                      ),
                    ],
                  ),
                  offset: const Offset(0, -12),
                ),
              ),
            ),
          ),
        ),
        AnimatedPositioned(
          duration: const Duration(milliseconds: 260),
          top: showCashToast ? 40 : -80,
          left: 0,
          right: 0,
          child: const Center(
            child: SuccessToast(text: 'Cash Berhasil Ditambah'),
          ),
        ),
      ],
    );
  }
}

class _HeroBalance extends StatelessWidget {
  const _HeroBalance({required this.balance});
  final int balance;

  @override
  Widget build(BuildContext context) {
    final abs = formatRupiah(balance.abs());
    final digits = abs.substring(2); // strip 'Rp'
    return RichText(
      text: TextSpan(
        style: AppText.hero,
        children: [
          if (balance < 0)
            TextSpan(
              text: '−',
              style: AppText.hero.copyWith(
                fontSize: 28,
                color: Colors.white38,
                letterSpacing: 0,
              ),
            ),
          TextSpan(
            text: 'Rp',
            style: AppText.hero.copyWith(
              fontSize: 26,
              color: Colors.white38,
              letterSpacing: 0,
            ),
          ),
          TextSpan(text: digits),
        ],
      ),
    );
  }
}

class _AllocationCard extends StatelessWidget {
  const _AllocationCard({required this.allocations, required this.onTap});

  final List<AllocationGroup> allocations;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final planCount = allocations.length;
    final remaining = allocations.fold<int>(
      0,
      (sum, group) => sum + group.remainingTotal,
    );
    final subtitle = planCount == 0
        ? 'Belum ada rencana · ketuk untuk mulai'
        : '$planCount rencana · sisa ${formatRupiah(remaining)}';

    return GestureDetector(
      onTap: onTap,
      child: GlassSurface(
        width: double.infinity,
        radius: 20,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.green, AppColors.greenDark],
                ),
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.green.withValues(alpha: 0.30),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(
                Icons.account_tree_rounded,
                color: Colors.white,
                size: 24,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Pembagian Uang',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.micro,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(
              Icons.chevron_right_rounded,
              color: Colors.white30,
              size: 22,
            ),
          ],
        ),
      ),
    );
  }
}
