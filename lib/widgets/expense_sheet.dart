import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/colors.dart';
import '../core/liquid_glass.dart';
import '../core/text_styles.dart';
import '../models/expense.dart';
import '../models/ui_models.dart';
import '../utils/formatters.dart';
import 'common_widgets.dart';

class ExpenseSheet extends StatefulWidget {
  const ExpenseSheet({super.key, this.initialExpense});

  final Expense? initialExpense;

  @override
  State<ExpenseSheet> createState() => _ExpenseSheetState();
}

class _ExpenseSheetState extends State<ExpenseSheet> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  ExpenseCategory _selectedCategory = ExpenseCategory.food;
  ExpenseSource _selectedSource = ExpenseSource.bank;

  bool get _isEditing => widget.initialExpense != null;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialExpense;
    if (initial != null) {
      _titleController.text = initial.title;
      _amountController.text = _groupThousands(initial.amount);
      _selectedCategory = initial.category;
      _selectedSource = initial.source;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  void _submit() {
    final amount = parseRupiah(_amountController.text);
    if (amount <= 0) {
      Navigator.pop(context);
      return;
    }
    Navigator.pop(
      context,
      ExpenseSheetResult.save(
        Expense(
          id:
              widget.initialExpense?.id ??
              DateTime.now().microsecondsSinceEpoch.toString(),
          title: _titleController.text.trim().isEmpty
              ? _selectedCategory.label
              : _titleController.text.trim(),
          amount: amount,
          category: _selectedCategory,
          source: _selectedSource,
          createdAt: widget.initialExpense?.createdAt ?? DateTime.now(),
          sourceTransactionId: widget.initialExpense?.sourceTransactionId,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxHeight = math.max(
          320.0,
          constraints.maxHeight - bottomInset - 12,
        );
        return Padding(
          padding: EdgeInsets.fromLTRB(16, 0, 16, bottomInset + 8),
          child: Align(
            alignment: Alignment.bottomCenter,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: maxHeight),
              child: GlassSurface(
                width: double.infinity,
                radius: 32,
                bright: true,
                child: SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Drag handle
                        Center(
                          child: Container(
                            width: 40,
                            height: 4,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.28),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        _Header(isEditing: _isEditing),
                        const SizedBox(height: 22),
                        // Nominal — the focal point
                        _AmountField(controller: _amountController),
                        const SizedBox(height: 18),
                        const _SectionLabel(text: 'NAMA PENGELUARAN'),
                        const SizedBox(height: 10),
                        ZeflowInput(
                          controller: _titleController,
                          hintText: 'Mis. Nasi Padang',
                        ),
                        const SizedBox(height: 22),
                        const _SectionLabel(text: 'SUMBER DANA'),
                        const SizedBox(height: 10),
                        SlidingSegmentedControl(
                          segments: [
                            for (final s in ExpenseSource.values)
                              SegmentData(icon: s.icon, label: s.label),
                          ],
                          selectedIndex: ExpenseSource.values.indexOf(
                            _selectedSource,
                          ),
                          onChanged: (i) => setState(
                            () => _selectedSource = ExpenseSource.values[i],
                          ),
                        ),
                        const SizedBox(height: 22),
                        const _SectionLabel(text: 'KATEGORI'),
                        const SizedBox(height: 12),
                        _ExpenseCategorySelector(
                          selected: _selectedCategory,
                          onChanged: (c) =>
                              setState(() => _selectedCategory = c),
                        ),
                        const SizedBox(height: 26),
                        if (_isEditing) ...[
                          SizedBox(
                            width: double.infinity,
                            child: ActionButton(
                              text: 'Batalkan Pengeluaran',
                              background: Colors.white,
                              foreground: AppColors.background,
                              onPressed: () => Navigator.pop(
                                context,
                                const ExpenseSheetResult.delete(),
                              ),
                              liquidGlass: true,
                            ),
                          ),
                          const SizedBox(height: 10),
                        ],
                        SizedBox(
                          width: double.infinity,
                          child: ActionButton(
                            text: _isEditing ? 'Simpan Perubahan' : 'Simpan',
                            background: AppColors.green,
                            foreground: AppColors.background,
                            liquidGlass: true,
                            onPressed: _submit,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

// ── Header ────────────────────────────────────────────────────────────────────

class _Header extends StatelessWidget {
  const _Header({required this.isEditing});

  final bool isEditing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.green, AppColors.greenDark],
            ),
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: AppColors.green.withValues(alpha: 0.42),
                blurRadius: 16,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Icon(
            isEditing ? Icons.edit_rounded : Icons.add_rounded,
            color: AppColors.background,
            size: 24,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                isEditing ? 'Edit Pengeluaran' : 'Tambah Pengeluaran',
                style: AppText.section,
              ),
              const SizedBox(height: 2),
              Text(
                isEditing
                    ? 'Perbarui detail pengeluaran'
                    : 'Catat pengeluaran baru kamu',
                style: const TextStyle(
                  fontSize: 12.5,
                  color: Colors.white54,
                  height: 1.2,
                ),
              ),
            ],
          ),
        ),
        GestureDetector(
          onTap: () => Navigator.pop(context),
          behavior: HitTestBehavior.opaque,
          child: Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.10),
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.18),
                width: 1,
              ),
            ),
            child: const Icon(
              Icons.close_rounded,
              color: Colors.white70,
              size: 18,
            ),
          ),
        ),
      ],
    );
  }
}

// ── Amount (hero) ─────────────────────────────────────────────────────────────

class _AmountField extends StatefulWidget {
  const _AmountField({required this.controller});

  final TextEditingController controller;

  @override
  State<_AmountField> createState() => _AmountFieldState();
}

class _AmountFieldState extends State<_AmountField> {
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChange);
  }

  void _onFocusChange() => setState(() {});

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChange);
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final focused = _focusNode.hasFocus;
    return GestureDetector(
      onTap: () => _focusNode.requestFocus(),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.white.withValues(alpha: focused ? 0.16 : 0.10),
              Colors.white.withValues(alpha: focused ? 0.07 : 0.04),
            ],
          ),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: focused
                ? AppColors.green.withValues(alpha: 0.65)
                : Colors.white.withValues(alpha: 0.20),
            width: focused ? 1.5 : 1,
          ),
          boxShadow: focused
              ? [
                  BoxShadow(
                    color: AppColors.green.withValues(alpha: 0.22),
                    blurRadius: 22,
                    offset: const Offset(0, 6),
                  ),
                ]
              : null,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'NOMINAL',
              style: TextStyle(
                fontSize: 11,
                color: Colors.white54,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  'Rp',
                  style: TextStyle(
                    fontSize: 22,
                    color: Colors.white.withValues(alpha: 0.85),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(width: 6),
                IntrinsicWidth(
                  child: TextField(
                    controller: widget.controller,
                    focusNode: _focusNode,
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    cursorColor: AppColors.green,
                    inputFormatters: [_RupiahInputFormatter()],
                    style: const TextStyle(
                      fontSize: 38,
                      color: Colors.white,
                      fontWeight: FontWeight.w300,
                      letterSpacing: -0.5,
                      height: 1.0,
                    ),
                    decoration: InputDecoration(
                      isCollapsed: true,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      hintText: '0',
                      hintStyle: TextStyle(
                        fontSize: 38,
                        color: Colors.white.withValues(alpha: 0.22),
                        fontWeight: FontWeight.w300,
                        letterSpacing: -0.5,
                        height: 1.0,
                      ),
                    ),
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

class _RupiahInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) {
      return const TextEditingValue(text: '');
    }
    final formatted = _groupThousands(int.parse(digits));
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

String _groupThousands(int value) {
  final digits = value.abs().toString();
  final buffer = StringBuffer();
  for (int i = 0; i < digits.length; i++) {
    final remaining = digits.length - i;
    buffer.write(digits[i]);
    if (remaining > 1 && remaining % 3 == 1) {
      buffer.write('.');
    }
  }
  return buffer.toString();
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 11,
        color: Colors.white54,
        fontWeight: FontWeight.w600,
        letterSpacing: 1.2,
      ),
    );
  }
}

// ── Category Selector ─────────────────────────────────────────────────────────

class _ExpenseCategorySelector extends StatelessWidget {
  const _ExpenseCategorySelector({
    required this.selected,
    required this.onChanged,
  });

  final ExpenseCategory selected;
  final ValueChanged<ExpenseCategory> onChanged;

  @override
  Widget build(BuildContext context) {
    final categories = ExpenseCategory.values;
    final liquid = StyleScope.liquidGlassOf(context);
    return Row(
      children: [
        for (int i = 0; i < categories.length; i++) ...[
          Expanded(
            child: _CategoryTile(
              category: categories[i],
              selected: categories[i] == selected,
              liquid: liquid,
              onTap: () => onChanged(categories[i]),
            ),
          ),
          if (i < categories.length - 1) const SizedBox(width: 8),
        ],
      ],
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.category,
    required this.selected,
    required this.liquid,
    required this.onTap,
  });

  final ExpenseCategory category;
  final bool selected;
  final bool liquid;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AspectRatio(
            aspectRatio: 1,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOutCubic,
              decoration: BoxDecoration(
                gradient: selected
                    ? const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [AppColors.green, AppColors.greenDark],
                      )
                    : LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: liquid
                            ? [
                                Colors.white.withValues(alpha: 0.18),
                                Colors.white.withValues(alpha: 0.07),
                              ]
                            : [AppColors.cardLight, AppColors.card],
                      ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: selected
                      ? AppColors.green.withValues(alpha: 0.55)
                      : Colors.white.withValues(alpha: liquid ? 0.18 : 0.08),
                  width: selected ? 1.5 : 1,
                ),
                boxShadow: selected
                    ? [
                        BoxShadow(
                          color: AppColors.green.withValues(alpha: 0.45),
                          blurRadius: 16,
                          offset: const Offset(0, 5),
                        ),
                      ]
                    : [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.28),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
              ),
              child: Icon(
                category.icon,
                color: selected ? AppColors.background : Colors.white,
                size: 24,
              ),
            ),
          ),
          const SizedBox(height: 7),
          AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 220),
            style: TextStyle(
              color: selected ? AppColors.green : Colors.white70,
              fontSize: 11,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              letterSpacing: 0.1,
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                category.label,
                textAlign: TextAlign.center,
                maxLines: 1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
