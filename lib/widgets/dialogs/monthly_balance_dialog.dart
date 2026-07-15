import 'package:flutter/material.dart';

import '../../core/colors.dart';
import '../../core/liquid_glass.dart';
import '../../core/text_styles.dart';
import '../../utils/date_helpers.dart';
import '../../utils/formatters.dart';
import '../common_widgets.dart';

class MonthlyBalanceDialog extends StatefulWidget {
  const MonthlyBalanceDialog({super.key, required this.monthKey});

  final String monthKey;

  @override
  State<MonthlyBalanceDialog> createState() => _MonthlyBalanceDialogState();
}

class _MonthlyBalanceDialogState extends State<MonthlyBalanceDialog> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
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
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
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
                    Icons.calendar_month_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Saldo Bulan Ini', style: AppText.section),
                    const SizedBox(height: 2),
                    Text(
                      monthLabel(widget.monthKey),
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.white38,
                        letterSpacing: 0.1,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 22),

            const Text(
              'SALDO AWAL',
              style: TextStyle(
                fontSize: 11,
                color: Colors.white54,
                fontWeight: FontWeight.w500,
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 10),
            ZeflowInput(
              controller: _controller,
              keyboardType: TextInputType.number,
              centered: true,
              textStyle: AppText.dialogAmount,
              prefixText: 'Rp ',
              hintText: '0',
              inputFormatters: [RupiahDigitsFormatter()],
            ),
            const SizedBox(height: 10),
            const Text(
              'Masukkan total saldo bank kamu di awal bulan ini.',
              style: TextStyle(
                fontSize: 12,
                color: Colors.white38,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 24),

            Row(
              children: [
                Expanded(
                  child: ActionButton(
                    text: 'Nanti',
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
                    onPressed: () =>
                        Navigator.pop(context, parseRupiah(_controller.text)),
                    liquidGlass: true,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
