import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/colors.dart';
import '../core/liquid_glass.dart';
import '../core/text_styles.dart';
import '../models/ui_models.dart';
import '../models/zeflow_data.dart';
import '../utils/formatters.dart';
import '../widgets/bank_picker.dart';
import '../widgets/common_widgets.dart';
import '../widgets/profile_cluster.dart';
import '../widgets/settings/adjustment_panels.dart';
import '../widgets/settings/style_mode_tile.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({
    super.key,
    required this.data,
    required this.notificationAccessEnabled,
    required this.onSave,
    required this.onChangeProfileImage,
    required this.onOpenNotificationSettings,
    required this.onRefreshNotificationAccess,
  });

  final ZeFlowData data;
  final bool notificationAccessEnabled;
  final ValueChanged<SettingsResult> onSave;
  final VoidCallback onChangeProfileImage;
  final VoidCallback onOpenNotificationSettings;
  final VoidCallback onRefreshNotificationAccess;

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late final TextEditingController _balanceAdjustmentController;
  late final TextEditingController _cashAdjustmentController;
  late final TextEditingController _budgetController;
  late final TextEditingController _weeklyLimitController;
  late final TextEditingController _nameController;
  late List<String> _wallets;
  late String _selectedWallet;
  BalanceAdjustMode _balanceMode = BalanceAdjustMode.add;
  CashAdjustMode _cashMode = CashAdjustMode.addFromBalance;
  bool _showBalanceEditor = false;
  bool _showCashEditor = false;
  late bool _liquidGlassEnabled;
  late int _liquidGlassLevel;
  late int _liquidGlassTransparency;
  late bool _allocationEnabled;

  @override
  void initState() {
    super.initState();
    _balanceAdjustmentController = TextEditingController();
    _cashAdjustmentController = TextEditingController();
    _budgetController = TextEditingController(
      text: formatRupiah(widget.data.budget),
    );
    _weeklyLimitController = TextEditingController(
      text: formatRupiah(widget.data.weeklyLimit),
    );
    _nameController = TextEditingController(text: widget.data.name);
    _wallets = List<String>.from(widget.data.wallets);
    _selectedWallet = widget.data.wallet;
    _liquidGlassEnabled = widget.data.liquidGlassEnabled;
    _liquidGlassLevel = widget.data.liquidGlassLevel;
    _liquidGlassTransparency = widget.data.liquidGlassTransparency;
    _allocationEnabled = widget.data.allocationEnabled;
  }

  @override
  void dispose() {
    _balanceAdjustmentController.dispose();
    _cashAdjustmentController.dispose();
    _budgetController.dispose();
    _weeklyLimitController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final profileClusterSize = math.min(screenWidth * 0.56, 230.0);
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
          child: FadingScrollView(
            topFade: 120,
            bottomFade: 80,
            padding: const EdgeInsets.fromLTRB(24, 34, 24, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                reveal(
                  0,
                  Center(child: Text('Pengaturan', style: AppText.title)),
                  offset: const Offset(0, -10),
                ),
                const SizedBox(height: 18),
                reveal(
                  1,
                  Center(
                    child: ProfileCluster(
                      size: profileClusterSize,
                      avatarScale: 0.56,
                      imagePath: widget.data.profileImagePath,
                      editable: true,
                      onTap: widget.onChangeProfileImage,
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                reveal(
                  2,
                  StyleModeTile(
                    enabled: _liquidGlassEnabled,
                    level: _liquidGlassLevel,
                    transparency: _liquidGlassTransparency,
                    onChanged: (value) =>
                        setState(() => _liquidGlassEnabled = value),
                    onLevelChanged: (value) =>
                        setState(() => _liquidGlassLevel = value),
                    onTransparencyChanged: (value) =>
                        setState(() => _liquidGlassTransparency = value),
                  ),
                ),
                const SizedBox(height: 18),
                reveal(
                  2,
                  _FeatureToggleTile(
                    icon: Icons.account_tree_rounded,
                    title: 'Pembagian Uang',
                    subtitle:
                        'Alokasikan saldo ke rencana & checklist pengeluaran',
                    value: _allocationEnabled,
                    onChanged: (value) =>
                        setState(() => _allocationEnabled = value),
                  ),
                ),
                const SizedBox(height: 18),
                reveal(
                  3,
                  EditableAmountSummary(
                    title: 'Saldo',
                    amount: widget.data.balance,
                    actionText: _showBalanceEditor
                        ? 'Tutup edit saldo'
                        : 'Edit saldo',
                    onTap: () => setState(
                      () => _showBalanceEditor = !_showBalanceEditor,
                    ),
                  ),
                ),
                AnimatedSettingsPanel(
                  visible: _showBalanceEditor,
                  child: AdjustmentPanel(
                    previousLabel: 'Saldo sebelumnya',
                    previousAmount: widget.data.balance,
                    mode: _balanceMode,
                    onModeChanged: (mode) =>
                        setState(() => _balanceMode = mode),
                    controller: _balanceAdjustmentController,
                    previewAmount: () {
                      final delta = _balanceMode.apply(
                        parseRupiah(_balanceAdjustmentController.text),
                      );
                      return math.max(0, widget.data.balance + delta);
                    },
                    previewLabel: 'Saldo setelah disimpan',
                    saveText: 'Simpan Perubahan Saldo',
                    onSave: () => _save(includeCash: false),
                  ),
                ),
                const SizedBox(height: 18),
                reveal(
                  4,
                  EditableAmountSummary(
                    title: 'Cash',
                    amount: widget.data.cash,
                    actionText: _showCashEditor
                        ? 'Tutup edit cash'
                        : 'Edit cash',
                    onTap: () =>
                        setState(() => _showCashEditor = !_showCashEditor),
                  ),
                ),
                AnimatedSettingsPanel(
                  visible: _showCashEditor,
                  child: CashAdjustmentPanel(
                    currentBalance: widget.data.balance,
                    currentCash: widget.data.cash,
                    mode: _cashMode,
                    onModeChanged: (mode) => setState(() => _cashMode = mode),
                    controller: _cashAdjustmentController,
                    onSave: () => _save(includeBalance: false),
                  ),
                ),
                const SizedBox(height: 26),
                reveal(5, Text('Budget Bulan Ini', style: AppText.section)),
                const SizedBox(height: 14),
                reveal(
                  6,
                  ZeflowInput(
                    controller: _budgetController,
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(height: 26),
                reveal(
                  7,
                  Text('Limit Belanja Mingguan', style: AppText.section),
                ),
                const SizedBox(height: 14),
                reveal(
                  8,
                  ZeflowInput(
                    controller: _weeklyLimitController,
                    keyboardType: TextInputType.number,
                    hintText: 'Rp500.000',
                  ),
                ),
                const SizedBox(height: 26),
                reveal(9, Text('Nama', style: AppText.section)),
                const SizedBox(height: 14),
                reveal(10, ZeflowInput(controller: _nameController)),
                const SizedBox(height: 26),
                reveal(11, Text('Wallet', style: AppText.section)),
                const SizedBox(height: 14),
                for (var i = 0; i < _wallets.length; i++) ...[
                  reveal(
                    12 + i,
                    WalletButton(
                      text: _wallets[i],
                      selected: _wallets[i] == _selectedWallet,
                      onTap: () =>
                          setState(() => _selectedWallet = _wallets[i]),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                reveal(
                  14,
                  _BankAddButton(
                    onAdd: (name) => setState(() {
                      if (!_wallets.contains(name)) _wallets.add(name);
                      _selectedWallet = name;
                    }),
                  ),
                ),
                const SizedBox(height: 28),
                reveal(
                  15,
                  NotificationAccessPanel(
                    enabled: widget.notificationAccessEnabled,
                    onOpenSettings: widget.onOpenNotificationSettings,
                    onRefresh: widget.onRefreshNotificationAccess,
                  ),
                ),
                const SizedBox(height: 104),
                reveal(
                  16,
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: _save,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        side: const BorderSide(color: AppColors.stroke),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        textStyle: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      child: const Text('Simpan Pengaturan'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _save({bool includeBalance = true, bool includeCash = true}) {
    final balanceAdjustment = includeBalance
        ? parseRupiah(_balanceAdjustmentController.text)
        : 0;
    final cashAdjustment = includeCash
        ? _cashAdjustment()
        : CashAdjustment.zero;
    widget.onSave(
      SettingsResult(
        name: _nameController.text,
        balanceDelta: _balanceMode.apply(balanceAdjustment),
        cashDelta: cashAdjustment.cashDelta,
        cashBalanceDelta: cashAdjustment.balanceDelta,
        budget: parseRupiah(_budgetController.text),
        weeklyLimit: parseRupiah(_weeklyLimitController.text),
        liquidGlassEnabled: _liquidGlassEnabled,
        liquidGlassLevel: _liquidGlassLevel,
        liquidGlassTransparency: _liquidGlassTransparency,
        allocationEnabled: _allocationEnabled,
        wallets: _wallets,
        wallet: _selectedWallet,
      ),
    );
  }

  CashAdjustment _cashAdjustment() {
    final amount = parseRupiah(_cashAdjustmentController.text);
    if (amount <= 0) {
      return CashAdjustment.zero;
    }

    return switch (_cashMode) {
      CashAdjustMode.addFromBalance => CashAdjustment(
        cashDelta: math.min(amount, math.max(0, widget.data.balance)),
        balanceDelta: -math.min(amount, math.max(0, widget.data.balance)),
      ),
      CashAdjustMode.returnToBalance => CashAdjustment(
        cashDelta: -math.min(amount, widget.data.cash),
        balanceDelta: math.min(amount, widget.data.cash),
      ),
      CashAdjustMode.reduceOnly => CashAdjustment(
        cashDelta: -math.min(amount, widget.data.cash),
        balanceDelta: 0,
      ),
    };
  }
}

class _FeatureToggleTile extends StatelessWidget {
  const _FeatureToggleTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return GlassSurface(
      width: double.infinity,
      radius: 18,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: value
                  ? AppColors.green.withValues(alpha: 0.18)
                  : Colors.white.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: value ? AppColors.green : Colors.white54,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(color: Colors.white54, fontSize: 12.5),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: Colors.white,
            activeTrackColor: AppColors.green,
          ),
        ],
      ),
    );
  }
}

class _BankAddButton extends StatelessWidget {
  const _BankAddButton({required this.onAdd});

  final ValueChanged<String> onAdd;

  @override
  Widget build(BuildContext context) {
    final liquid = StyleScope.liquidGlassOf(context);
    const row = Row(
      children: [
        Icon(
          Icons.add_circle_outline_rounded,
          color: AppColors.green,
          size: 20,
        ),
        SizedBox(width: 12),
        Text(
          'Tambah Bank / Dompet',
          style: TextStyle(color: Colors.white70, fontSize: 15),
        ),
      ],
    );

    return GestureDetector(
      onTap: () async {
        final result = await showBankPickerSheet(context);
        if (result != null) onAdd(result);
      },
      child: liquid
          ? const GlassSurface(
              width: double.infinity,
              radius: 14,
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: row,
            )
          : Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.stroke),
              ),
              child: row,
            ),
    );
  }
}
