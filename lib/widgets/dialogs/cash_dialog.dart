import 'package:flutter/material.dart';

import '../../core/colors.dart';
import '../../core/liquid_glass.dart';
import '../../core/text_styles.dart';
import '../../models/ui_models.dart';
import '../../utils/formatters.dart';
import '../common_widgets.dart';

class CashDialog extends StatefulWidget {
  const CashDialog({
    super.key,
    required this.currentCash,
    required this.currentBalance,
  });

  final int currentCash;
  final int currentBalance;

  @override
  State<CashDialog> createState() => _CashDialogState();
}

class _CashDialogState extends State<CashDialog> {
  final TextEditingController _controller = TextEditingController();
  CashMoveMode _mode = CashMoveMode.toCash;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final amount = parseRupiah(_controller.text);

    Navigator.pop(context, CashTransferResult(mode: _mode, amount: amount));
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 22),
      backgroundColor: Colors.transparent,
      child: LiquidPopCard(
        radius: 32,
        bright: true,
        padding: const EdgeInsets.fromLTRB(22, 24, 22, 22),
        child: Padding(
          padding: EdgeInsets.zero,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [AppColors.green, AppColors.greenDark],
                      ),
                      borderRadius: BorderRadius.circular(13),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.green.withValues(alpha: 0.38),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.swap_horiz_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Pindah Cash', style: AppText.section),
                      const SizedBox(height: 2),
                      const Text(
                        'Transfer antara saldo & cash',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.white38,
                          letterSpacing: 0.1,
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 20),

              _BalanceSummary(
                balance: widget.currentBalance,
                cash: widget.currentCash,
              ),

              const SizedBox(height: 20),

              const _DialogSectionLabel(text: 'Arah Transfer'),
              const SizedBox(height: 10),

              SlidingSegmentedControl(
                height: 60,
                fontSize: 13,
                iconSize: 18,
                segments: const [
                  SegmentData(
                    icon: Icons.account_balance_rounded,
                    label: 'Bank → Cash',
                  ),
                  SegmentData(
                    icon: Icons.savings_rounded,
                    label: 'Cash → Bank',
                  ),
                ],
                selectedIndex: _mode == CashMoveMode.toCash ? 0 : 1,
                onChanged: (i) {
                  setState(() {
                    _mode = i == 0 ? CashMoveMode.toCash : CashMoveMode.toBank;
                  });
                },
              ),

              const SizedBox(height: 20),

              const _DialogSectionLabel(text: 'Nominal'),
              const SizedBox(height: 10),

              _MoneyInput(controller: _controller),

              const SizedBox(height: 24),

              Row(
                children: [
                  Expanded(
                    child: ActionButton(
                      text: 'Batal',
                      background: Colors.white.withValues(alpha: 0.18),
                      foreground: Colors.white,
                      onPressed: () => Navigator.pop(context),
                      liquidGlass: true,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ActionButton(
                      text: 'Simpan',
                      background: AppColors.green,
                      foreground: AppColors.background,
                      onPressed: _submit,
                      liquidGlass: true,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MoneyInput extends StatelessWidget {
  const _MoneyInput({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final liquid = StyleScope.liquidGlassOf(context);

    return Container(
      height: 92,
      padding: const EdgeInsets.symmetric(horizontal: 28),
      decoration: BoxDecoration(
        color: liquid
            ? Colors.white.withValues(alpha: 0.08)
            : AppColors.cardSoft,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: liquid
              ? Colors.white.withValues(alpha: 0.85)
              : AppColors.stroke.withValues(alpha: 0.7),
          width: 1.6,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text('Rp ', style: AppText.dialogAmount),
          Expanded(
            child: TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              inputFormatters: [RupiahDigitsFormatter()],
              textAlign: TextAlign.left,
              maxLines: 1,
              style: AppText.dialogAmount,
              cursorColor: Colors.white,
              decoration: const InputDecoration(
                hintText: '0',
                hintStyle: TextStyle(color: Colors.white38),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                disabledBorder: InputBorder.none,
                errorBorder: InputBorder.none,
                focusedErrorBorder: InputBorder.none,
                isCollapsed: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DialogSectionLabel extends StatelessWidget {
  const _DialogSectionLabel({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 12,
        color: Colors.white54,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.8,
      ),
    );
  }
}

class _BalanceSummary extends StatelessWidget {
  const _BalanceSummary({required this.balance, required this.cash});

  final int balance;
  final int cash;

  @override
  Widget build(BuildContext context) {
    final liquid = StyleScope.liquidGlassOf(context);

    return Container(
      decoration: BoxDecoration(
        color: liquid
            ? Colors.white.withValues(alpha: 0.08)
            : AppColors.cardSoft,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: liquid
              ? Colors.white.withValues(alpha: 0.14)
              : AppColors.stroke.withValues(alpha: 0.6),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      child: Row(
        children: [
          Expanded(
            child: _BalanceItem(
              icon: Icons.account_balance_rounded,
              label: 'Saldo Bank',
              amount: balance,
            ),
          ),
          Container(
            width: 1,
            height: 36,
            color: Colors.white.withValues(alpha: 0.12),
          ),
          Expanded(
            child: _BalanceItem(
              icon: Icons.payments_rounded,
              label: 'Cash',
              amount: cash,
              alignEnd: true,
            ),
          ),
        ],
      ),
    );
  }
}

class _BalanceItem extends StatelessWidget {
  const _BalanceItem({
    required this.icon,
    required this.label,
    required this.amount,
    this.alignEnd = false,
  });

  final IconData icon;
  final String label;
  final int amount;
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
                Icon(icon, size: 13, color: Colors.white38),
                const SizedBox(width: 5),
              ],
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  color: Colors.white38,
                  letterSpacing: 0.3,
                ),
              ),
              if (alignEnd) ...[
                const SizedBox(width: 5),
                Icon(icon, size: 13, color: Colors.white38),
              ],
            ],
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: alignEnd ? Alignment.centerRight : Alignment.centerLeft,
            child: Text(
              formatRupiah(amount),
              style: const TextStyle(
                fontSize: 16,
                color: Colors.white,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
