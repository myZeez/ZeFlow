import 'package:flutter/material.dart';

import '../core/colors.dart';
import '../core/liquid_glass.dart';
import '../core/text_styles.dart';
import '../models/allocation.dart';
import '../utils/formatters.dart';
import '../widgets/common_widgets.dart';

/// "Pembagian Uang" — envelope-style allocation plans. Each plan groups checkable
/// items. Checking an item first asks for the actual amount spent (may differ
/// from the plan) via a confirm dialog, then spends it from the main balance
/// (via [onCheckItem]); unchecking refunds it (via [onUncheckItem]). Structural
/// edits (add/rename/delete plans & items) go through [onAllocationsChanged].
///
/// All popups on this page use a real [Dialog] (matching CashDialog /
/// MonthlyBalanceDialog) rather than a bare Center+Padding wrapper — Dialog is
/// what gives Flutter a proper modal focus/semantics scope. An earlier version
/// skipped it, which let leftover keyboard/IME state bleed into a subsequently
/// opened popup as a spurious underline under its text.
class AllocationPage extends StatelessWidget {
  const AllocationPage({
    super.key,
    required this.allocations,
    required this.balance,
    required this.onBack,
    required this.onCheckItem,
    required this.onUncheckItem,
    required this.onAllocationsChanged,
  });

  final List<AllocationGroup> allocations;
  final int balance;
  final VoidCallback onBack;
  final void Function(String groupId, String itemId, int actualAmount)
  onCheckItem;
  final void Function(String groupId, String itemId) onUncheckItem;
  final ValueChanged<List<AllocationGroup>> onAllocationsChanged;

  String _newId() => DateTime.now().microsecondsSinceEpoch.toString();

  void _addGroup(String title) {
    onAllocationsChanged([
      ...allocations,
      AllocationGroup(id: _newId(), title: title, items: const []),
    ]);
  }

  void _renameGroup(String groupId, String title) {
    onAllocationsChanged([
      for (final group in allocations)
        if (group.id == groupId) group.copyWith(title: title) else group,
    ]);
  }

  void _deleteGroup(String groupId) {
    onAllocationsChanged(
      allocations.where((group) => group.id != groupId).toList(),
    );
  }

  void _addItem(String groupId, String label, int amount) {
    onAllocationsChanged([
      for (final group in allocations)
        if (group.id == groupId)
          group.copyWith(
            items: [
              ...group.items,
              AllocationItem(id: _newId(), label: label, amount: amount),
            ],
          )
        else
          group,
    ]);
  }

  void _editItem(String groupId, String itemId, String label, int amount) {
    onAllocationsChanged([
      for (final group in allocations)
        if (group.id == groupId)
          group.copyWith(
            items: [
              for (final item in group.items)
                if (item.id == itemId)
                  item.copyWith(label: label, amount: amount)
                else
                  item,
            ],
          )
        else
          group,
    ]);
  }

  void _deleteItem(String groupId, String itemId) {
    onAllocationsChanged([
      for (final group in allocations)
        if (group.id == groupId)
          group.copyWith(
            items: group.items.where((item) => item.id != itemId).toList(),
          )
        else
          group,
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final totalPlanned = allocations.fold<int>(
      0,
      (sum, group) => sum + group.total,
    );
    final totalDone = allocations.fold<int>(
      0,
      (sum, group) => sum + group.doneTotal,
    );
    final totalRemaining = totalPlanned - totalDone;

    return SafeArea(
      child: FadingScrollView(
        topFade: 60,
        bottomFade: 90,
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
        children: [
          Row(
            children: [
              _RoundIconButton(icon: Icons.arrow_back_rounded, onTap: onBack),
              const SizedBox(width: 12),
              Text(
                'Pembagian Uang',
                style: AppText.title.copyWith(fontSize: 24),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _SummaryCard(
            planned: totalPlanned,
            done: totalDone,
            remaining: totalRemaining,
          ),
          const SizedBox(height: 22),
          if (allocations.isEmpty)
            const EmptyState(
              text:
                  'Belum ada rencana. Ketuk "Tambah Rencana" untuk mulai '
                  'mengalokasikan uangmu.',
              icon: Icons.account_tree_rounded,
            )
          else
            for (final group in allocations) ...[
              _GroupCard(
                group: group,
                onRequestCheck: (item) =>
                    _confirmCheckItem(context, group.id, item),
                onUncheckItem: (itemId) => onUncheckItem(group.id, itemId),
                onAddItem: () => _promptItem(context).then((result) {
                  if (result != null) {
                    _addItem(group.id, result.label, result.amount);
                  }
                }),
                onEditItem: (item) => _promptItem(context, initial: item).then((
                  result,
                ) {
                  if (result != null) {
                    _editItem(group.id, item.id, result.label, result.amount);
                  }
                }),
                onDeleteItem: (item) => _deleteItem(group.id, item.id),
                onRename: () =>
                    _promptTitle(context, initial: group.title).then((title) {
                      if (title != null) _renameGroup(group.id, title);
                    }),
                onDelete: () => _confirmDeleteGroup(context, group),
              ),
              const SizedBox(height: 16),
            ],
          const SizedBox(height: 4),
          _AddPlanButton(
            onTap: () => _promptTitle(context).then((title) {
              if (title != null) _addGroup(title);
            }),
          ),
        ],
      ),
    );
  }

  // Checking an item asks for the actual amount spent first — it may differ
  // from the planned amount (e.g. planned Rp30.000, actually only Rp25.000).
  Future<void> _confirmCheckItem(
    BuildContext context,
    String groupId,
    AllocationItem item,
  ) async {
    final amount = await showFluidDialog<int>(
      context: context,
      builder: (_) => _ConfirmAmountDialog(item: item),
    );
    if (amount != null) {
      onCheckItem(groupId, item.id, amount);
    }
  }

  Future<void> _confirmDeleteGroup(
    BuildContext context,
    AllocationGroup group,
  ) async {
    final confirmed = await showFluidDialog<bool>(
      context: context,
      builder: (_) => _ConfirmDeleteDialog(group: group),
    );
    if (confirmed == true) {
      _deleteGroup(group.id);
    }
  }

  Future<String?> _promptTitle(BuildContext context, {String? initial}) {
    return showFluidDialog<String>(
      context: context,
      builder: (_) => _PlanFormDialog(initialTitle: initial),
    );
  }

  Future<({String label, int amount})?> _promptItem(
    BuildContext context, {
    AllocationItem? initial,
  }) {
    return showFluidDialog<({String label, int amount})>(
      context: context,
      builder: (_) => _ItemFormDialog(initial: initial),
    );
  }
}

// ── List-page widgets ────────────────────────────────────────────────────────

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.planned,
    required this.done,
    required this.remaining,
  });

  final int planned;
  final int done;
  final int remaining;

  @override
  Widget build(BuildContext context) {
    final progress = planned == 0 ? 0.0 : (done / planned).clamp(0.0, 1.0);
    return GlassSurface(
      width: double.infinity,
      radius: 22,
      bright: true,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Total Dialokasikan', style: AppText.micro),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(formatRupiah(planned), style: AppText.amountLarge),
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: Colors.white.withValues(alpha: 0.08),
              valueColor: const AlwaysStoppedAnimation(AppColors.green),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _MiniStat(
                  label: 'Terpakai',
                  amount: done,
                  color: AppColors.green,
                ),
              ),
              Container(
                width: 1,
                height: 30,
                color: Colors.white.withValues(alpha: 0.08),
              ),
              Expanded(
                child: _MiniStat(
                  label: 'Sisa Rencana',
                  amount: remaining,
                  color: Colors.white,
                  alignEnd: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({
    required this.label,
    required this.amount,
    required this.color,
    this.alignEnd = false,
  });

  final String label;
  final int amount;
  final Color color;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: alignEnd
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        Text(label, style: AppText.micro),
        const SizedBox(height: 3),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            formatRupiah(amount),
            style: TextStyle(
              color: color,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

class _GroupCard extends StatelessWidget {
  const _GroupCard({
    required this.group,
    required this.onRequestCheck,
    required this.onUncheckItem,
    required this.onAddItem,
    required this.onEditItem,
    required this.onDeleteItem,
    required this.onRename,
    required this.onDelete,
  });

  final AllocationGroup group;
  final ValueChanged<AllocationItem> onRequestCheck;
  final ValueChanged<String> onUncheckItem;
  final VoidCallback onAddItem;
  final ValueChanged<AllocationItem> onEditItem;
  final ValueChanged<AllocationItem> onDeleteItem;
  final VoidCallback onRename;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return GlassSurface(
      width: double.infinity,
      radius: 20,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      group.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      group.items.isEmpty
                          ? 'Belum ada item'
                          : '${group.doneCount}/${group.items.length} selesai · '
                                'sisa ${formatRupiah(group.remainingTotal)}',
                      style: AppText.micro,
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                icon: const Icon(
                  Icons.more_horiz_rounded,
                  color: Colors.white54,
                ),
                color: AppColors.cardLight,
                onSelected: (value) {
                  switch (value) {
                    case 'add':
                      onAddItem();
                    case 'rename':
                      onRename();
                    case 'delete':
                      onDelete();
                  }
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(value: 'add', child: Text('Tambah item')),
                  PopupMenuItem(value: 'rename', child: Text('Ubah nama')),
                  PopupMenuItem(value: 'delete', child: Text('Hapus rencana')),
                ],
              ),
            ],
          ),
          if (group.items.isNotEmpty) const SizedBox(height: 6),
          for (final item in group.items)
            _ItemRow(
              item: item,
              onToggle: () =>
                  item.done ? onUncheckItem(item.id) : onRequestCheck(item),
              onEdit: () => onEditItem(item),
              onDelete: () => onDeleteItem(item),
            ),
          const SizedBox(height: 6),
          GestureDetector(
            onTap: onAddItem,
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: const [
                  Icon(
                    Icons.add_circle_outline_rounded,
                    color: AppColors.green,
                    size: 18,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Tambah item',
                    style: TextStyle(color: AppColors.green, fontSize: 14),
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

class _ItemRow extends StatelessWidget {
  const _ItemRow({
    required this.item,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  final AllocationItem item;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          GestureDetector(
            onTap: onToggle,
            behavior: HitTestBehavior.opaque,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: item.done ? AppColors.green : Colors.transparent,
                borderRadius: BorderRadius.circular(9),
                border: Border.all(
                  color: item.done
                      ? AppColors.green
                      : Colors.white.withValues(alpha: 0.35),
                  width: 1.6,
                ),
              ),
              child: item.done
                  ? const Icon(
                      Icons.check_rounded,
                      color: Colors.white,
                      size: 18,
                    )
                  : null,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: GestureDetector(
              onTap: onEdit,
              behavior: HitTestBehavior.opaque,
              child: Text(
                item.label.isEmpty ? 'Item' : item.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: item.done ? Colors.white38 : Colors.white,
                  fontSize: 15,
                  decoration: item.done ? TextDecoration.lineThrough : null,
                  decorationColor: Colors.white38,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (item.done &&
                  item.actualAmount != null &&
                  item.actualAmount != item.amount)
                Text(
                  formatRupiah(item.amount),
                  style: const TextStyle(
                    color: Colors.white24,
                    fontSize: 11,
                    decoration: TextDecoration.lineThrough,
                  ),
                ),
              Text(
                formatRupiah(item.spentAmount),
                style: TextStyle(
                  color: item.done ? Colors.white38 : Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          GestureDetector(
            onTap: onDelete,
            behavior: HitTestBehavior.opaque,
            child: const Padding(
              padding: EdgeInsets.only(left: 8),
              child: Icon(Icons.close_rounded, color: Colors.white24, size: 18),
            ),
          ),
        ],
      ),
    );
  }
}

class _AddPlanButton extends StatelessWidget {
  const _AddPlanButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.green.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.green.withValues(alpha: 0.5)),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.add_rounded, color: AppColors.green, size: 20),
            SizedBox(width: 8),
            Text(
              'Tambah Rencana',
              style: TextStyle(
                color: AppColors.green,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: GlassSurface(
        radius: 30,
        padding: const EdgeInsets.all(10),
        child: Icon(icon, color: Colors.white, size: 22),
      ),
    );
  }
}

// ── Popups ───────────────────────────────────────────────────────────────────
//
// All four popups below follow the exact same shell used by CashDialog /
// MonthlyBalanceDialog: a real Material `Dialog` (transparent background,
// symmetric inset padding) wrapping `LiquidPopCard`, a header row (gradient
// icon + title/subtitle), body content, then a Row of two `ActionButton`s.

class _DialogHeader extends StatelessWidget {
  const _DialogHeader({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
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
          child: Icon(icon, color: Colors.white, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title, style: AppText.section),
              const SizedBox(height: 2),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.white38,
                  letterSpacing: 0.1,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PlanFormDialog extends StatefulWidget {
  const _PlanFormDialog({this.initialTitle});

  final String? initialTitle;

  @override
  State<_PlanFormDialog> createState() => _PlanFormDialogState();
}

class _PlanFormDialogState extends State<_PlanFormDialog> {
  late final TextEditingController _controller;

  bool get _isEditing => widget.initialTitle != null;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialTitle ?? '');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    final title = _controller.text.trim();
    if (title.isEmpty) {
      return;
    }
    Navigator.pop(context, title);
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
            _DialogHeader(
              icon: Icons.account_tree_rounded,
              title: _isEditing ? 'Ubah Nama' : 'Rencana Baru',
              subtitle: 'Beri nama rencana alokasimu',
            ),
            const SizedBox(height: 20),
            ZeflowInput(
              controller: _controller,
              hintText: 'mis. Servis Motor, Laundry',
            ),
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
                    onPressed: _save,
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

class _ItemFormDialog extends StatefulWidget {
  const _ItemFormDialog({this.initial});

  final AllocationItem? initial;

  @override
  State<_ItemFormDialog> createState() => _ItemFormDialogState();
}

class _ItemFormDialogState extends State<_ItemFormDialog> {
  late final TextEditingController _labelController;
  late final TextEditingController _amountController;

  bool get _isEditing => widget.initial != null;

  @override
  void initState() {
    super.initState();
    _labelController = TextEditingController(text: widget.initial?.label ?? '');
    _amountController = TextEditingController(
      text: widget.initial == null
          ? ''
          : formatRupiah(widget.initial!.amount).replaceFirst('Rp', ''),
    );
  }

  @override
  void dispose() {
    _labelController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  void _save() {
    final label = _labelController.text.trim();
    final amount = parseRupiah(_amountController.text);
    if (label.isEmpty && amount <= 0) {
      return;
    }
    Navigator.pop(context, (label: label, amount: amount));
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
            _DialogHeader(
              icon: Icons.playlist_add_rounded,
              title: _isEditing ? 'Ubah Item' : 'Item Baru',
              subtitle: 'mis. Minggu 1, Minggu 2',
            ),
            const SizedBox(height: 20),
            ZeflowInput(controller: _labelController, hintText: 'Nama item'),
            const SizedBox(height: 12),
            ZeflowInput(
              controller: _amountController,
              keyboardType: TextInputType.number,
              centered: true,
              textStyle: AppText.dialogAmount,
              prefixText: 'Rp ',
              hintText: '0',
              inputFormatters: [RupiahDigitsFormatter()],
            ),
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
                    onPressed: _save,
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

/// Shown when checking an item off — confirms the actual amount spent, which
/// may differ from the item's planned amount. Prefilled with the plan so a
/// plain tap-to-confirm keeps the original behaviour.
class _ConfirmAmountDialog extends StatefulWidget {
  const _ConfirmAmountDialog({required this.item});

  final AllocationItem item;

  @override
  State<_ConfirmAmountDialog> createState() => _ConfirmAmountDialogState();
}

class _ConfirmAmountDialogState extends State<_ConfirmAmountDialog> {
  late final TextEditingController _amountController;

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController(
      text: formatRupiah(widget.item.amount).replaceFirst('Rp', ''),
    );
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  void _confirm() {
    final entered = parseRupiah(_amountController.text);
    final amount = entered > 0 ? entered : widget.item.amount;
    Navigator.pop(context, amount);
  }

  @override
  Widget build(BuildContext context) {
    final label = widget.item.label.isEmpty ? 'Item' : widget.item.label;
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
            _DialogHeader(
              icon: Icons.check_rounded,
              title: 'Konfirmasi Jumlah',
              subtitle: '$label · rencana ${formatRupiah(widget.item.amount)}',
            ),
            const SizedBox(height: 20),
            ZeflowInput(
              controller: _amountController,
              keyboardType: TextInputType.number,
              centered: true,
              textStyle: AppText.dialogAmount,
              prefixText: 'Rp ',
              hintText: '0',
              inputFormatters: [RupiahDigitsFormatter()],
            ),
            const SizedBox(height: 10),
            const Text(
              'Ubah jika biaya sebenarnya berbeda dari rencana.',
              style: TextStyle(color: Colors.white38, fontSize: 12),
            ),
            const SizedBox(height: 20),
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
                    text: 'Centang',
                    background: AppColors.green,
                    foreground: AppColors.background,
                    onPressed: _confirm,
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

class _ConfirmDeleteDialog extends StatelessWidget {
  const _ConfirmDeleteDialog({required this.group});

  final AllocationGroup group;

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
            _DialogHeader(
              icon: Icons.delete_outline_rounded,
              title: 'Hapus rencana?',
              subtitle: group.title,
            ),
            const SizedBox(height: 16),
            Text(
              '"${group.title}" beserta ${group.items.length} item akan '
              'dihapus. Item yang sudah dicentang tidak otomatis '
              'dikembalikan.',
              style: const TextStyle(
                color: Colors.white60,
                fontSize: 13,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 22),
            Row(
              children: [
                Expanded(
                  child: ActionButton(
                    text: 'Batal',
                    background: Colors.white.withValues(alpha: 0.18),
                    foreground: Colors.white,
                    onPressed: () => Navigator.pop(context, false),
                    liquidGlass: true,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ActionButton(
                    text: 'Hapus',
                    background: AppColors.red,
                    foreground: Colors.white,
                    onPressed: () => Navigator.pop(context, true),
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
