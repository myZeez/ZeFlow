import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:zeflow/main.dart';
import 'package:zeflow/models/zeflow_data.dart';
import 'package:zeflow/services/store.dart';

void main() {
  const channel = MethodChannel('zeflow/notifications');

  setUp(() {
    ZeFlowStore.resetMemoryForTesting();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          return switch (call.method) {
            'loadZeflowData' => null,
            'saveZeflowData' => null,
            'isNotificationListenerEnabled' => false,
            'getPendingBankTransactions' => <Object?>[],
            'consumeQuickExpenseRequest' => false,
            'updateHomeWidget' => null,
            _ => null,
          };
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  testWidgets('first install opens onboarding', (WidgetTester tester) async {
    await tester.pumpWidget(const ZeFlowApp());
    await tester.pumpAndSettle();

    expect(find.text('Selamat datang di ZeFlow'), findsOneWidget);
    expect(find.text('Mulai'), findsOneWidget);
  });

  testWidgets('onboarding saves local data and opens dashboard', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ZeFlowApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Mulai'));
    await tester.pumpAndSettle();

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'Zeez');
    await tester.enterText(fields.at(1), 'Bank BRI');
    await tester.enterText(fields.at(2), '1000000');
    await tester.enterText(fields.at(3), '750000');

    await tester.ensureVisible(find.text('Masuk ZeFlow'));
    await tester.tap(find.text('Masuk ZeFlow'));
    await tester.pumpAndSettle();

    expect(find.text('Saldo Anda'), findsOneWidget);
    expect(find.text('Rp1.000.000'), findsWidgets);
    expect(find.text('Dashboard'), findsOneWidget);
    expect(find.text('Belum ada pengeluaran bulan ini'), findsOneWidget);
  });

  test('month rollover starts with empty editable balance', () {
    final data = ZeFlowData.initial().copyWith(
      hasOnboarded: true,
      currentMonthKey: '2026-05',
      balancePromptMonthKey: '2026-05',
      monthlyBalance: 1400000,
      budget: 750000,
      cash: 50000,
    );

    final rolled = data.rolloverIfNeeded(DateTime(2026, 6));

    expect(rolled.currentMonthKey, '2026-06');
    expect(rolled.monthlyBalance, 0);
    expect(rolled.balancePromptMonthKey, '');
    expect(rolled.budget, 750000);
    expect(rolled.monthlyRecords.single.monthlyBalance, 1400000);
  });
}
