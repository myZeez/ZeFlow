import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'core/colors.dart';
import 'core/liquid_glass.dart';
import 'models/allocation.dart';
import 'models/bank_transaction.dart';
import 'models/expense.dart';
import 'models/ui_models.dart';
import 'models/zeflow_data.dart';
import 'pages/allocation_page.dart';
import 'pages/dashboard_page.dart';
import 'pages/history_page.dart';
import 'pages/notification_inbox_page.dart';
import 'pages/onboarding_page.dart';
import 'pages/settings_page.dart';
import 'services/notification_bridge.dart';
import 'services/store.dart';
import 'utils/date_helpers.dart';
import 'utils/formatters.dart';
import 'widgets/bottom_dock.dart';
import 'widgets/common_widgets.dart';
import 'widgets/dialogs/cash_dialog.dart';
import 'widgets/dialogs/monthly_balance_dialog.dart';
import 'widgets/expense_sheet.dart';

void main() {
  runApp(const ZeFlowApp());
}

class ZeFlowApp extends StatelessWidget {
  const ZeFlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ZeFlow',
      scrollBehavior: const _NoStretchScrollBehavior(),
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.background,
        textTheme: GoogleFonts.plusJakartaSansTextTheme(
          ThemeData.dark().textTheme,
        ),
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.green,
          brightness: Brightness.dark,
        ),
      ),
      home: const ZeFlowHome(),
    );
  }
}

/// Removes Android's stretch/glow overscroll indicator. The stretch effect
/// wraps scroll content in an isolating saveLayer + distortion shader during
/// overscroll, which breaks the liquid glass BackdropFilter sampling (the glass
/// reads an empty/black, stretched layer) → dark background + glitch at the
/// top/bottom limits. Clamping with no indicator keeps the glass backdrop clean.
class _NoStretchScrollBehavior extends MaterialScrollBehavior {
  const _NoStretchScrollBehavior();

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    return child;
  }
}

class ZeFlowHome extends StatefulWidget {
  const ZeFlowHome({super.key});

  @override
  State<ZeFlowHome> createState() => _ZeFlowHomeState();
}

class _ZeFlowHomeState extends State<ZeFlowHome> with WidgetsBindingObserver {
  final ZeFlowStore _store = ZeFlowStore();
  final ZeFlowNotificationBridge _notificationBridge =
      ZeFlowNotificationBridge();
  int _selectedPage = 0;
  int _pageDirection = 1;
  final List<int> _pageHistory = <int>[];
  ZeFlowData? _data;
  bool _showCashToast = false;
  bool _notificationAccessEnabled = false;
  bool _monthlyBalancePromptOpen = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _notificationBridge.onTransaction = _handleBankTransaction;
    _loadData();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _notificationBridge.onTransaction = null;
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _loadData();
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = _data;
    if (data == null) {
      return const LoadingPage();
    }

    if (!data.hasOnboarded) {
      return OnboardingPage(onComplete: _completeOnboarding);
    }

    final currentMonth = MonthlyRecord.fromCurrent(data);
    final selectedRecord = _selectedPage == 1
        ? _selectedHistoryRecord(data)
        : currentMonth;

    final Widget page = switch (_selectedPage) {
      0 => DashboardPage(
        profileImagePath: data.profileImagePath,
        balance: data.balance,
        income: data.monthlyBalance,
        spent: data.spent,
        budget: data.budget,
        cash: data.cash,
        expenses: data.expenses.take(3).toList(),
        bankTransactions: data.bankTransactions.take(3).toList(),
        allocationEnabled: data.allocationEnabled,
        allocations: data.allocations,
        showCashToast: _showCashToast,
        onOpenNotifications: _openNotificationsPage,
        onOpenSettings: () => _selectPage(3),
        onAddExpense: _showAddExpenseSheet,
        onEditExpense: _showEditExpenseSheet,
        onWithdrawCash: _showCashSheet,
        onSeeAll: () => _selectPage(1),
        onOpenAllocation: _openAllocationPage,
      ),
      1 => HistoryPage(
        selectedMonthKey: selectedRecord.monthKey,
        records: [currentMonth, ...data.monthlyRecords.reversed],
        record: selectedRecord,
        weeklyLimit: data.weeklyLimit,
        weeklySpent: selectedRecord.monthKey == currentMonth.monthKey
            ? currentWeekExpenseTotal(data.expenses)
            : 0,
        onMonthChanged: _setHistoryMonth,
        onEditExpense: selectedRecord.monthKey == currentMonth.monthKey
            ? _showEditExpenseSheet
            : null,
      ),
      2 => NotificationInboxPage(
        transactions: data.bankTransactions,
        onMarkIncome: (transaction) => _updateBankTransaction(
          transaction.copyWith(
            direction: BankTransactionDirection.income,
            status: BankTransactionStatus.applied,
          ),
        ),
        onMarkExpense: (transaction) => _updateBankTransaction(
          transaction.copyWith(
            direction: BankTransactionDirection.expense,
            status: BankTransactionStatus.applied,
          ),
        ),
        onIgnore: (transaction) => _updateBankTransaction(
          transaction.copyWith(status: BankTransactionStatus.ignored),
        ),
        onRefresh: _refreshNotificationStatus,
        onOpenSettings: () => _selectPage(3),
      ),
      4 => AllocationPage(
        allocations: data.allocations,
        balance: data.balance,
        onBack: _goBackPage,
        onCheckItem: _checkAllocationItem,
        onUncheckItem: _uncheckAllocationItem,
        onAllocationsChanged: _setAllocations,
      ),
      _ => SettingsPage(
        data: data,
        notificationAccessEnabled: _notificationAccessEnabled,
        onSave: _saveSettings,
        onChangeProfileImage: _changeProfileImage,
        onOpenNotificationSettings: _openNotificationSettings,
        onRefreshNotificationAccess: _refreshNotificationStatus,
      ),
    };

    return PopScope(
      canPop: _pageHistory.isEmpty && _selectedPage == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _goBackPage();
        }
      },
      child: Scaffold(
        body: StyleScope(
          liquidGlass: data.liquidGlassEnabled,
          liquidGlassLevel: data.liquidGlassLevel,
          liquidGlassTransparency: data.liquidGlassTransparency,
          child: LiquidGlassBackdrop(
            enabled: data.liquidGlassEnabled,
            child: Stack(
              children: [
                AnimatedSwitcher(
                  duration: Duration(
                    milliseconds: data.liquidGlassEnabled ? 120 : 320,
                  ),
                  reverseDuration: Duration(
                    milliseconds: data.liquidGlassEnabled ? 80 : 240,
                  ),
                  layoutBuilder: (currentChild, previousChildren) {
                    return currentChild ?? const SizedBox.shrink();
                  },
                  switchInCurve: data.liquidGlassEnabled
                      ? Curves.easeOutQuart
                      : Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  transitionBuilder: (child, animation) {
                    if (data.liquidGlassEnabled) {
                      return child;
                    }
                    final childKey = child.key;
                    final isIncoming =
                        childKey is ValueKey<int> &&
                        childKey.value == _selectedPage;
                    final slideDirection = isIncoming
                        ? _pageDirection.toDouble()
                        : -_pageDirection.toDouble();
                    final curved = CurvedAnimation(
                      parent: animation,
                      curve: data.liquidGlassEnabled
                          ? Curves.easeOutQuart
                          : Curves.easeOutCubic,
                      reverseCurve: Curves.easeInCubic,
                    );
                    final slide = Tween<Offset>(
                      begin: Offset(
                        (data.liquidGlassEnabled ? 0.045 : 0.08) *
                            slideDirection,
                        0.012,
                      ),
                      end: Offset.zero,
                    ).animate(curved);
                    return FadeTransition(
                      opacity: curved,
                      child: SlideTransition(position: slide, child: child),
                    );
                  },
                  child: KeyedSubtree(
                    key: ValueKey<int>(_selectedPage),
                    child: page,
                  ),
                ),
                if (_selectedPage == 0 || _selectedPage == 1)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: SafeArea(
                      top: false,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 18),
                        child: Center(
                          child: BottomDock(
                            selectedPage: _selectedPage,
                            onChanged: _selectPage,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _selectPage(int index) {
    if (index == _selectedPage) {
      return;
    }
    setState(() {
      _pageHistory.add(_selectedPage);
      if (_pageHistory.length > 20) {
        _pageHistory.removeAt(0);
      }
      _pageDirection = index > _selectedPage ? 1 : -1;
      _selectedPage = index;
    });
  }

  void _goBackPage() {
    if (_pageHistory.isEmpty) {
      if (_selectedPage != 0) {
        setState(() {
          _pageDirection = -1;
          _selectedPage = 0;
        });
      }
      return;
    }

    final previousPage = _pageHistory.removeLast();
    setState(() {
      _pageDirection = previousPage > _selectedPage ? 1 : -1;
      _selectedPage = previousPage;
    });
  }

  void _openNotificationsPage() {
    _refreshNotificationStatus();
    _selectPage(2);
  }

  void _openAllocationPage() => _selectPage(4);

  // Add / edit / delete / reorder allocation plans — pure data, no balance side
  // effects (money only moves when an item is checked).
  Future<void> _setAllocations(List<AllocationGroup> allocations) async {
    final data = _data;
    if (data == null) {
      return;
    }
    await _persist(data.copyWith(allocations: allocations));
  }

  // Check an allocation item using a confirmed actual amount (which may differ
  // from the item's planned amount — e.g. planned Rp30.000, actually spent
  // Rp25.000). Spends [actualAmount] from the main balance by creating a bank
  // expense (which also shows in Riwayat).
  Future<void> _checkAllocationItem(
    String groupId,
    String itemId,
    int actualAmount,
  ) async {
    final data = _data;
    if (data == null) {
      return;
    }
    final groups = List<AllocationGroup>.from(data.allocations);
    final groupIndex = groups.indexWhere((group) => group.id == groupId);
    if (groupIndex == -1) {
      return;
    }
    final group = groups[groupIndex];
    final items = List<AllocationItem>.from(group.items);
    final itemIndex = items.indexWhere((item) => item.id == itemId);
    if (itemIndex == -1) {
      return;
    }
    final item = items[itemIndex];
    if (item.done) {
      return;
    }

    var expenses = data.expenses;
    final label = item.label.trim();
    final title = group.title.trim().isEmpty
        ? (label.isEmpty ? 'Alokasi' : label)
        : (label.isEmpty
              ? group.title.trim()
              : '${group.title.trim()} · $label');
    String? expenseId;
    if (actualAmount > 0) {
      expenseId = 'alloc-${DateTime.now().microsecondsSinceEpoch}';
      expenses = [
        Expense(
          id: expenseId,
          title: title,
          amount: actualAmount,
          category: ExpenseCategory.other,
          source: ExpenseSource.bank,
          createdAt: DateTime.now(),
        ),
        ...expenses,
      ];
    }
    items[itemIndex] = item.copyWith(
      done: true,
      expenseId: expenseId,
      doneAt: DateTime.now(),
      actualAmount: actualAmount,
    );

    groups[groupIndex] = group.copyWith(items: items);
    await _persist(data.copyWith(allocations: groups, expenses: expenses));
  }

  // Uncheck an allocation item, refunding the balance by removing the expense
  // that was created when it was checked. Reversible, no confirmation needed.
  Future<void> _uncheckAllocationItem(String groupId, String itemId) async {
    final data = _data;
    if (data == null) {
      return;
    }
    final groups = List<AllocationGroup>.from(data.allocations);
    final groupIndex = groups.indexWhere((group) => group.id == groupId);
    if (groupIndex == -1) {
      return;
    }
    final group = groups[groupIndex];
    final items = List<AllocationItem>.from(group.items);
    final itemIndex = items.indexWhere((item) => item.id == itemId);
    if (itemIndex == -1) {
      return;
    }
    final item = items[itemIndex];
    if (!item.done) {
      return;
    }

    var expenses = data.expenses;
    if (item.expenseId != null) {
      expenses = expenses
          .where((expense) => expense.id != item.expenseId)
          .toList();
    }
    items[itemIndex] = item.copyWith(done: false, clearLink: true);

    groups[groupIndex] = group.copyWith(items: items);
    await _persist(data.copyWith(allocations: groups, expenses: expenses));
  }

  Future<void> _loadData() async {
    final loaded = await _store.load();
    var normalized = loaded.rolloverIfNeeded(DateTime.now());
    normalized = _pruneNotificationInbox(normalized);
    if (normalized != loaded) {
      await _store.save(normalized);
    }
    if (mounted) {
      setState(() => _data = normalized);
    }
    await _refreshNotificationAccess();
    await _loadPendingBankTransactions();
    await _notificationBridge.updateHomeWidget();
    _showMonthlyBalancePromptIfNeeded();
    await _openQuickExpenseFromWidgetIfNeeded();
  }

  Future<void> _persist(ZeFlowData data) async {
    setState(() => _data = data);
    await _store.save(data);
    await _notificationBridge.updateHomeWidget();
  }

  Future<void> _refreshNotificationAccess() async {
    final enabled = await _notificationBridge.isNotificationAccessEnabled();
    if (mounted) {
      setState(() => _notificationAccessEnabled = enabled);
    }
  }

  void _showMonthlyBalancePromptIfNeeded() {
    final data = _data;
    if (data == null ||
        !data.hasOnboarded ||
        _monthlyBalancePromptOpen ||
        data.balancePromptMonthKey == data.currentMonthKey) {
      return;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final promptData = _data;
      if (!mounted ||
          promptData == null ||
          !promptData.hasOnboarded ||
          _monthlyBalancePromptOpen ||
          promptData.balancePromptMonthKey == promptData.currentMonthKey) {
        return;
      }

      _monthlyBalancePromptOpen = true;
      final balance = await showFluidDialog<int>(
        context: context,
        barrierDismissible: false,
        builder: (_) => _styleScoped(
          promptData,
          MonthlyBalanceDialog(monthKey: promptData.currentMonthKey),
        ),
      );

      final latest = _data;
      if (!mounted || latest == null) {
        _monthlyBalancePromptOpen = false;
        return;
      }

      await _persist(
        latest.copyWith(
          monthlyBalance: balance ?? latest.monthlyBalance,
          balancePromptMonthKey: latest.currentMonthKey,
        ),
      );
      _monthlyBalancePromptOpen = false;
    });
  }

  Future<void> _openNotificationSettings() async {
    await _notificationBridge.openNotificationSettings();
    await _refreshNotificationStatus();
  }

  Future<void> _refreshNotificationStatus() async {
    await _refreshNotificationAccess();
    await _loadPendingBankTransactions();
    final data = _data;
    if (data != null) {
      final pruned = _pruneNotificationInbox(data);
      if (pruned != data) {
        await _persist(pruned);
      }
    }
  }

  Future<void> _loadPendingBankTransactions() async {
    final transactions = await _notificationBridge.getPendingTransactions();
    for (final transaction in transactions) {
      await _handleBankTransaction(transaction);
    }
  }

  Future<void> _openQuickExpenseFromWidgetIfNeeded() async {
    final data = _data;
    if (data == null || !data.hasOnboarded) {
      return;
    }
    final shouldOpen = await _notificationBridge.consumeQuickExpenseRequest();
    if (!shouldOpen || !mounted) {
      return;
    }
    if (_selectedPage != 0) {
      _selectPage(0);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _showAddExpenseSheet();
      }
    });
  }

  Future<void> _handleBankTransaction(BankTransaction transaction) async {
    final data = _data;
    if (data == null) {
      return;
    }
    if (transaction.amount <= 0) {
      return;
    }
    if (data.bankTransactions.any((item) => item.id == transaction.id)) {
      return;
    }
    final appliedTransaction = transaction.copyWith(
      status: BankTransactionStatus.applied,
    );
    final appliedData = _applyBankTransaction(data, appliedTransaction);
    await _persist(
      appliedData.copyWith(
        bankTransactions: [
          appliedTransaction,
          ...data.bankTransactions,
        ].take(40).toList(),
      ),
    );
  }

  ZeFlowData _pruneNotificationInbox(ZeFlowData data) {
    final transactionsById = <String, BankTransaction>{
      for (final transaction in data.bankTransactions)
        if (transaction.amount > 0) transaction.id: transaction,
    };

    for (final expense in data.expenses) {
      final transactionId = expense.sourceTransactionId;
      if (transactionId == null ||
          expense.source != ExpenseSource.bank ||
          transactionsById.containsKey(transactionId)) {
        continue;
      }
      transactionsById[transactionId] = BankTransaction(
        id: transactionId,
        source: _sourceFromBankExpenseTitle(expense.title),
        title: expense.title,
        amount: expense.amount,
        direction: BankTransactionDirection.expense,
        status: BankTransactionStatus.applied,
        createdAt: expense.createdAt,
      );
    }

    // Drop notifications older than 30 days, then cap the inbox length.
    final cutoff = DateTime.now().subtract(const Duration(days: 30));
    final transactions =
        transactionsById.values
            .where((transaction) => transaction.createdAt.isAfter(cutoff))
            .toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final pruned = transactions.take(40).toList();

    if (pruned.length == data.bankTransactions.length &&
        pruned.every(
          (transaction) => data.bankTransactions.any(
            (item) => item.id == transaction.id && item.amount > 0,
          ),
        )) {
      return data;
    }
    return data.copyWith(bankTransactions: pruned);
  }

  String _sourceFromBankExpenseTitle(String title) {
    for (final prefix in const ['Transaksi ', 'Dana masuk ']) {
      if (title.startsWith(prefix) && title.length > prefix.length) {
        return title.substring(prefix.length).trim();
      }
    }
    return 'Bank';
  }

  Future<void> _updateBankTransaction(BankTransaction updated) async {
    final data = _data;
    if (data == null) {
      return;
    }
    final oldIndex = data.bankTransactions.indexWhere(
      (item) => item.id == updated.id,
    );
    if (oldIndex == -1) {
      return;
    }

    final old = data.bankTransactions[oldIndex];
    var next = _reverseBankTransaction(data, old);
    next = _applyBankTransaction(next, updated);

    final transactions = List<BankTransaction>.from(data.bankTransactions);
    transactions[oldIndex] = updated;
    await _persist(next.copyWith(bankTransactions: transactions));
  }

  ZeFlowData _applyBankTransaction(
    ZeFlowData data,
    BankTransaction transaction,
  ) {
    if (transaction.status != BankTransactionStatus.applied) {
      return data;
    }
    if (transaction.amount <= 0) {
      return data;
    }
    if (transaction.direction == BankTransactionDirection.income) {
      return data.copyWith(
        monthlyBalance: data.monthlyBalance + transaction.amount,
      );
    }

    final expense = Expense(
      id: transaction.id,
      title: transaction.title,
      amount: transaction.amount,
      category: ExpenseCategory.other,
      source: ExpenseSource.bank,
      createdAt: transaction.createdAt,
      sourceTransactionId: transaction.id,
    );
    return data.copyWith(expenses: [expense, ...data.expenses]);
  }

  ZeFlowData _reverseBankTransaction(
    ZeFlowData data,
    BankTransaction transaction,
  ) {
    if (transaction.status != BankTransactionStatus.applied) {
      return data;
    }
    if (transaction.amount <= 0) {
      return data;
    }
    if (transaction.direction == BankTransactionDirection.income) {
      return data.copyWith(
        monthlyBalance: math.max(0, data.monthlyBalance - transaction.amount),
      );
    }

    return data.copyWith(
      expenses: data.expenses
          .where((expense) => expense.sourceTransactionId != transaction.id)
          .toList(),
    );
  }

  Future<void> _completeOnboarding(OnboardingResult result) async {
    final wallet = result.wallet.trim().isEmpty
        ? 'Wallet Utama'
        : result.wallet.trim();
    await _persist(
      ZeFlowData.initial().copyWith(
        hasOnboarded: true,
        name: result.name.trim().isEmpty ? 'Zeez' : result.name.trim(),
        profileImagePath: null,
        monthlyBalance: result.initialBalance,
        budget: result.budget,
        weeklyLimit: defaultWeeklyLimit(result.budget),
        wallets: [wallet],
        wallet: wallet,
        currentMonthKey: makeMonthKey(DateTime.now()),
        balancePromptMonthKey: makeMonthKey(DateTime.now()),
      ),
    );
  }

  MonthlyRecord _selectedHistoryRecord(ZeFlowData data) {
    final current = MonthlyRecord.fromCurrent(data);
    if (_historyMonthKey == null || _historyMonthKey == current.monthKey) {
      return current;
    }
    return data.monthlyRecords.firstWhere(
      (record) => record.monthKey == _historyMonthKey,
      orElse: () => current,
    );
  }

  String? _historyMonthKey;

  void _setHistoryMonth(String monthKey) {
    setState(() => _historyMonthKey = monthKey);
  }

  Widget _styleScoped(ZeFlowData data, Widget child) {
    return StyleScope(
      liquidGlass: data.liquidGlassEnabled,
      liquidGlassLevel: data.liquidGlassLevel,
      liquidGlassTransparency: data.liquidGlassTransparency,
      child: child,
    );
  }

  Future<void> _saveSettings(SettingsResult result) async {
    final data = _data;
    if (data == null) {
      return;
    }

    final wallets = result.wallets
        .where((item) => item.trim().isNotEmpty)
        .toList();
    final normalizedWallets = wallets.isEmpty ? ['Wallet Utama'] : wallets;
    await _persist(
      data.copyWith(
        name: result.name.trim().isEmpty ? 'Zeez' : result.name.trim(),
        monthlyBalance: math.max(
          0,
          data.monthlyBalance + result.balanceDelta + result.cashBalanceDelta,
        ),
        balancePromptMonthKey: data.currentMonthKey,
        budget: result.budget,
        weeklyLimit: result.weeklyLimit <= 0
            ? defaultWeeklyLimit(result.budget)
            : result.weeklyLimit,
        cash: math.max(0, data.cash + result.cashDelta),
        liquidGlassEnabled: result.liquidGlassEnabled,
        liquidGlassLevel: result.liquidGlassLevel,
        liquidGlassTransparency: result.liquidGlassTransparency,
        allocationEnabled: result.allocationEnabled,
        wallets: normalizedWallets,
        wallet: normalizedWallets.contains(result.wallet)
            ? result.wallet
            : normalizedWallets.first,
      ),
    );
    _selectPage(0);
  }

  Future<void> _changeProfileImage() async {
    final data = _data;
    if (data == null) {
      return;
    }

    final bytes = await _notificationBridge.pickProfileImage();
    if (bytes == null || bytes.isEmpty) {
      return;
    }
    await _persist(data.copyWith(profileImagePath: base64Encode(bytes)));
  }

  Future<void> _showCashSheet() async {
    final data = _data;
    if (data == null) {
      return;
    }

    final result = await showFluidDialog<CashTransferResult>(
      context: context,
      builder: (_) => _styleScoped(
        data,
        CashDialog(currentCash: data.cash, currentBalance: data.balance),
      ),
    );
    if (result == null || result.amount <= 0) {
      return;
    }

    final amount = result.mode == CashMoveMode.toCash
        ? math.min(result.amount, math.max(0, data.balance))
        : math.min(result.amount, data.cash);
    if (amount <= 0) {
      return;
    }

    final next = result.mode == CashMoveMode.toCash
        ? data.copyWith(
            monthlyBalance: data.monthlyBalance - amount,
            cash: data.cash + amount,
          )
        : data.copyWith(
            monthlyBalance: data.monthlyBalance + amount,
            cash: data.cash - amount,
          );
    await _persist(next);
    setState(() => _showCashToast = true);

    await Future<void>.delayed(const Duration(seconds: 2));
    if (mounted) {
      setState(() => _showCashToast = false);
    }
  }

  Future<void> _showAddExpenseSheet() async {
    final data = _data;
    if (data == null) {
      return;
    }

    final result = await showModalBottomSheet<ExpenseSheetResult>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(
        alpha: data.liquidGlassEnabled ? 0.2 : 0.54,
      ),
      builder: (_) => _styleScoped(
        data,
        const BlurredSheetWrapper(
          child: FluidSheetEntrance(child: ExpenseSheet()),
        ),
      ),
    );
    final expense = result?.expense;
    if (expense != null) {
      await _persist(_applyManualExpense(data, expense));
    }
  }

  Future<void> _showEditExpenseSheet(Expense expense) async {
    final data = _data;
    if (data == null) {
      return;
    }

    final result = await showModalBottomSheet<ExpenseSheetResult>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(
        alpha: data.liquidGlassEnabled ? 0.2 : 0.54,
      ),
      builder: (_) => _styleScoped(
        data,
        BlurredSheetWrapper(
          child: FluidSheetEntrance(
            child: ExpenseSheet(initialExpense: expense),
          ),
        ),
      ),
    );
    if (result == null) {
      return;
    }

    if (result.delete) {
      await _persist(_deleteManualExpense(data, expense));
      return;
    }

    final updated = result.expense;
    if (updated != null) {
      await _persist(_replaceManualExpense(data, expense, updated));
    }
  }

  ZeFlowData _applyManualExpense(ZeFlowData data, Expense expense) {
    return _applyExpenseCash(
      data.copyWith(expenses: [expense, ...data.expenses]),
      expense,
    );
  }

  ZeFlowData _deleteManualExpense(ZeFlowData data, Expense expense) {
    final restored = _restoreExpenseCash(data, expense);
    return restored.copyWith(
      expenses: restored.expenses
          .where((item) => item.id != expense.id)
          .toList(),
    );
  }

  ZeFlowData _replaceManualExpense(
    ZeFlowData data,
    Expense oldExpense,
    Expense updatedExpense,
  ) {
    final restored = _restoreExpenseCash(data, oldExpense);
    final expenses = List<Expense>.from(restored.expenses);
    final index = expenses.indexWhere((item) => item.id == oldExpense.id);
    if (index == -1) {
      return data;
    }
    expenses[index] = updatedExpense;
    return _applyExpenseCash(
      restored.copyWith(expenses: expenses),
      updatedExpense,
    );
  }

  ZeFlowData _applyExpenseCash(ZeFlowData data, Expense expense) {
    if (expense.source != ExpenseSource.cash) {
      return data;
    }
    return data.copyWith(cash: math.max(0, data.cash - expense.amount));
  }

  ZeFlowData _restoreExpenseCash(ZeFlowData data, Expense expense) {
    if (expense.source != ExpenseSource.cash) {
      return data;
    }
    return data.copyWith(cash: data.cash + expense.amount);
  }
}
