import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../models/bank_transaction.dart';

class ZeFlowNotificationBridge {
  ZeFlowNotificationBridge() {
    _channel.setMethodCallHandler(_handleMethodCall);
  }

  static const MethodChannel _channel = MethodChannel('zeflow/notifications');

  ValueChanged<BankTransaction>? onTransaction;

  bool get _isAndroid {
    return !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  }

  Future<bool> isNotificationAccessEnabled() async {
    if (!_isAndroid) {
      return false;
    }
    try {
      return await _channel.invokeMethod<bool>(
            'isNotificationListenerEnabled',
          ) ??
          false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  Future<void> openNotificationSettings() async {
    if (!_isAndroid) {
      return;
    }
    try {
      await _channel.invokeMethod<void>('openNotificationAccessSettings');
    } on PlatformException {
      return;
    } on MissingPluginException {
      return;
    }
  }

  Future<bool> consumeQuickExpenseRequest() async {
    if (!_isAndroid) {
      return false;
    }
    try {
      return await _channel.invokeMethod<bool>('consumeQuickExpenseRequest') ??
          false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  Future<void> updateHomeWidget() async {
    if (!_isAndroid) {
      return;
    }
    try {
      await _channel.invokeMethod<void>('updateHomeWidget');
    } on PlatformException {
      return;
    } on MissingPluginException {
      return;
    }
  }

  Future<Uint8List?> pickProfileImage() async {
    if (!_isAndroid) {
      return null;
    }
    try {
      return await _channel.invokeMethod<Uint8List>('pickProfileImage');
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }

  Future<List<BankTransaction>> getPendingTransactions() async {
    if (!_isAndroid) {
      return const [];
    }
    try {
      final items = await _channel.invokeListMethod<Object?>(
        'getPendingBankTransactions',
      );
      return (items ?? const [])
          .whereType<Map<Object?, Object?>>()
          .map(BankTransaction.fromPlatform)
          .where((item) => item.id.isNotEmpty)
          .toList();
    } on PlatformException {
      return const [];
    } on MissingPluginException {
      return const [];
    }
  }

  Future<void> _handleMethodCall(MethodCall call) async {
    if (call.method != 'onBankTransaction') {
      return;
    }
    final arguments = call.arguments;
    if (arguments is Map<Object?, Object?>) {
      final transaction = BankTransaction.fromPlatform(arguments);
      if (transaction.id.isNotEmpty) {
        onTransaction?.call(transaction);
      }
    }
  }
}
