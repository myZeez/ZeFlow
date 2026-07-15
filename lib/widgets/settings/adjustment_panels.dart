import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../bank_picker.dart';

import '../../core/colors.dart';
import '../../core/liquid_glass.dart';
import '../../core/text_styles.dart';
import '../../models/ui_models.dart';
import '../../utils/formatters.dart';
import '../common_widgets.dart';

// ── Shared pill-style mode button ─────────────────────────────────────────────

class _PillButton extends StatelessWidget {
  const _PillButton({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final liquid = StyleScope.liquidGlassOf(context);
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
        height: 50,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          gradient: selected
              ? const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.green, AppColors.greenDark],
                )
              : null,
          color: selected
              ? null
              : (liquid
                    ? Colors.white.withValues(alpha: 0.10)
                    : AppColors.card),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected
                ? AppColors.green.withValues(alpha: 0.55)
                : (liquid
                      ? Colors.white.withValues(alpha: 0.18)
                      : AppColors.stroke),
            width: selected ? 1.5 : 1,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: AppColors.green.withValues(alpha: 0.40),
                    blurRadius: 16,
                    offset: const Offset(0, 5),
                  ),
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.20),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ]
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.22),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 18,
                color: selected ? AppColors.background : Colors.white,
              ),
              const SizedBox(width: 7),
              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 200),
                style: TextStyle(
                  color: selected ? AppColors.background : Colors.white,
                  fontSize: 14,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  letterSpacing: 0.1,
                ),
                child: Text(label),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Editable Amount Summary ───────────────────────────────────────────────────

class EditableAmountSummary extends StatelessWidget {
  const EditableAmountSummary({
    super.key,
    required this.title,
    required this.amount,
    required this.actionText,
    required this.onTap,
  });

  final String title;
  final int amount;
  final String actionText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GlassSurface(
      width: double.infinity,
      radius: 16,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppText.micro),
                const SizedBox(height: 6),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    formatRupiah(amount),
                    style: AppText.amountMedium,
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: onTap,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.green.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppColors.green.withValues(alpha: 0.35),
                ),
              ),
              child: Text(
                actionText,
                style: const TextStyle(
                  color: AppColors.green,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Amount Preview ────────────────────────────────────────────────────────────

class AmountPreview extends StatelessWidget {
  const AmountPreview({super.key, required this.label, required this.amount});

  final String label;
  final int amount;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 220),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      child: GlassSurface(
        key: ValueKey<String>('$label-$amount'),
        width: double.infinity,
        radius: 12,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Expanded(child: Text(label, style: AppText.micro)),
            const SizedBox(width: 10),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Text(
                  formatRupiah(amount),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Adjustment Panel (Balance) ────────────────────────────────────────────────

class AdjustmentPanel extends StatelessWidget {
  const AdjustmentPanel({
    super.key,
    required this.previousLabel,
    required this.previousAmount,
    required this.mode,
    required this.onModeChanged,
    required this.controller,
    required this.previewAmount,
    required this.previewLabel,
    required this.saveText,
    required this.onSave,
  });

  final String previousLabel;
  final int previousAmount;
  final BalanceAdjustMode mode;
  final ValueChanged<BalanceAdjustMode> onModeChanged;
  final TextEditingController controller;
  final int Function() previewAmount;
  final String previewLabel;
  final String saveText;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    return GlassSurface(
      width: double.infinity,
      radius: 16,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(previousLabel, style: AppText.micro),
          const SizedBox(height: 5),
          Text(
            formatRupiah(previousAmount),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _PillButton(
                  icon: Icons.add_rounded,
                  label: 'Tambah',
                  selected: mode == BalanceAdjustMode.add,
                  onTap: () => onModeChanged(BalanceAdjustMode.add),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _PillButton(
                  icon: Icons.remove_rounded,
                  label: 'Kurangi',
                  selected: mode == BalanceAdjustMode.subtract,
                  onTap: () => onModeChanged(BalanceAdjustMode.subtract),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ZeflowInput(
            controller: controller,
            keyboardType: TextInputType.number,
            hintText: 'Nominal perubahan',
          ),
          const SizedBox(height: 12),
          AnimatedBuilder(
            animation: controller,
            builder: (context, _) {
              return AmountPreview(
                label: previewLabel,
                amount: previewAmount(),
              );
            },
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ActionButton(
              text: saveText,
              background: AppColors.green,
              foreground: AppColors.background,
              liquidGlass: true,
              onPressed: onSave,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Cash Adjustment Panel ─────────────────────────────────────────────────────

class CashAdjustmentPanel extends StatelessWidget {
  const CashAdjustmentPanel({
    super.key,
    required this.currentBalance,
    required this.currentCash,
    required this.mode,
    required this.onModeChanged,
    required this.controller,
    required this.onSave,
  });

  final int currentBalance;
  final int currentCash;
  final CashAdjustMode mode;
  final ValueChanged<CashAdjustMode> onModeChanged;
  final TextEditingController controller;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    return GlassSurface(
      width: double.infinity,
      radius: 16,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: MiniAmount(label: 'Saldo', amount: currentBalance),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: MiniAmount(label: 'Cash', amount: currentCash),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _PillButton(
            icon: Icons.account_balance_wallet_rounded,
            label: 'Tambah dari Saldo',
            selected: mode == CashAdjustMode.addFromBalance,
            onTap: () => onModeChanged(CashAdjustMode.addFromBalance),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _PillButton(
                  icon: Icons.savings_rounded,
                  label: 'Balik ke Saldo',
                  selected: mode == CashAdjustMode.returnToBalance,
                  onTap: () => onModeChanged(CashAdjustMode.returnToBalance),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _PillButton(
                  icon: Icons.remove_circle_outline_rounded,
                  label: 'Kurangi Cash',
                  selected: mode == CashAdjustMode.reduceOnly,
                  onTap: () => onModeChanged(CashAdjustMode.reduceOnly),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ZeflowInput(
            controller: controller,
            keyboardType: TextInputType.number,
            hintText: 'Nominal perubahan',
          ),
          const SizedBox(height: 12),
          AnimatedBuilder(
            animation: controller,
            builder: (context, _) {
              final adjustment = _previewAdjustment();
              return Column(
                children: [
                  AmountPreview(
                    label: 'Saldo setelah disimpan',
                    amount: math.max(
                      0,
                      currentBalance + adjustment.balanceDelta,
                    ),
                  ),
                  const SizedBox(height: 8),
                  AmountPreview(
                    label: 'Cash setelah disimpan',
                    amount: math.max(0, currentCash + adjustment.cashDelta),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ActionButton(
              text: 'Simpan Perubahan Cash',
              background: AppColors.green,
              foreground: AppColors.background,
              liquidGlass: true,
              onPressed: onSave,
            ),
          ),
        ],
      ),
    );
  }

  CashAdjustment _previewAdjustment() {
    final amount = parseRupiah(controller.text);
    if (amount <= 0) return CashAdjustment.zero;

    return switch (mode) {
      CashAdjustMode.addFromBalance => CashAdjustment(
        cashDelta: math.min(amount, math.max(0, currentBalance)),
        balanceDelta: -math.min(amount, math.max(0, currentBalance)),
      ),
      CashAdjustMode.returnToBalance => CashAdjustment(
        cashDelta: -math.min(amount, currentCash),
        balanceDelta: math.min(amount, currentCash),
      ),
      CashAdjustMode.reduceOnly => CashAdjustment(
        cashDelta: -math.min(amount, currentCash),
        balanceDelta: 0,
      ),
    };
  }
}

// ── Wallet Button ─────────────────────────────────────────────────────────────

class WalletButton extends StatelessWidget {
  const WalletButton({
    super.key,
    required this.text,
    required this.selected,
    required this.onTap,
  });

  final String text;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final liquid = StyleScope.liquidGlassOf(context);
    final bank = bankByName(text);
    final row = Row(
      children: [
        if (bank != null) ...[
          bankLogoWidget(bank, size: 30),
          const SizedBox(width: 10),
        ],
        Text(
          text,
          style: TextStyle(
            fontSize: 16,
            color: selected ? AppColors.green : Colors.white,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ],
    );

    if (liquid) {
      return GestureDetector(
        onTap: onTap,
        child: GlassSurface(
          width: double.infinity,
          radius: 14,
          bright: selected,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: row,
        ),
      );
    }

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          gradient: selected
              ? LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.green.withValues(alpha: 0.22),
                    AppColors.greenDark.withValues(alpha: 0.12),
                  ],
                )
              : null,
          color: selected ? null : AppColors.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected
                ? AppColors.green.withValues(alpha: 0.50)
                : AppColors.stroke,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: row,
      ),
    );
  }
}

// ── Add Wallet Field ──────────────────────────────────────────────────────────

class AddWalletField extends StatelessWidget {
  const AddWalletField({
    super.key,
    required this.controller,
    required this.onAdd,
  });

  final TextEditingController controller;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: ZeflowInput(controller: controller, hintText: 'Wallet baru'),
        ),
        const SizedBox(width: 10),
        GestureDetector(
          onTap: onAdd,
          child: Container(
            height: 58,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.green, AppColors.greenDark],
              ),
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: AppColors.green.withValues(alpha: 0.38),
                  blurRadius: 14,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            alignment: Alignment.center,
            child: const Text(
              'Tambah',
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ── Notification Access Panel ─────────────────────────────────────────────────

class NotificationAccessPanel extends StatelessWidget {
  const NotificationAccessPanel({
    super.key,
    required this.enabled,
    required this.onOpenSettings,
    required this.onRefresh,
  });

  final bool enabled;
  final VoidCallback onOpenSettings;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    final available =
        !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

    return GlassSurface(
      width: double.infinity,
      radius: 16,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                enabled
                    ? Icons.notifications_active_rounded
                    : Icons.notifications_none_rounded,
                color: enabled ? AppColors.green : Colors.white54,
                size: 22,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Listener Notifikasi', style: AppText.section),
                    const SizedBox(height: 4),
                    Text(
                      enabled
                          ? 'Aktif walau ZeFlow ditutup'
                          : 'Belum aktif untuk background',
                      style: AppText.micro,
                    ),
                  ],
                ),
              ),
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: enabled ? AppColors.green : AppColors.stroke,
                  shape: BoxShape.circle,
                  boxShadow: enabled
                      ? [
                          BoxShadow(
                            color: AppColors.green.withValues(alpha: 0.6),
                            blurRadius: 8,
                          ),
                        ]
                      : null,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            enabled
                ? 'Notifikasi transaksi disaring di background. Jika transaksi belum terbaca setelah update, buka akses lalu matikan dan nyalakan lagi ZeFlow.'
                : 'Aktifkan akses ini agar ZeFlow bisa membaca notifikasi bank/e-wallet tanpa app harus dibuka.',
            style: AppText.micro,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: ActionButton(
                  text: enabled ? 'Buka Akses' : 'Aktifkan',
                  background: enabled
                      ? Colors.white.withValues(alpha: 0.18)
                      : AppColors.green,
                  foreground: enabled ? Colors.white : AppColors.background,
                  liquidGlass: true,
                  onPressed: available ? onOpenSettings : onRefresh,
                ),
              ),
              const SizedBox(width: 10),
              GestureDetector(
                onTap: onRefresh,
                child: Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.18),
                    ),
                  ),
                  child: const Icon(
                    Icons.refresh_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
