import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../models/zeflow_data.dart';

class ZeFlowStore {
  static const String _key = 'zeflow_data_v1';
  static const MethodChannel _channel = MethodChannel('zeflow/notifications');
  static String? _memoryCache;

  @visibleForTesting
  static void resetMemoryForTesting() {
    _memoryCache = null;
  }

  bool get _isAndroid {
    return !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  }

  Future<ZeFlowData> load() async {
    final raw = await _readRaw();
    if (raw == null) {
      return ZeFlowData.initial();
    }
    try {
      return ZeFlowData.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return ZeFlowData.initial();
    }
  }

  Future<void> save(ZeFlowData data) async {
    await _writeRaw(jsonEncode(data.toJson()));
  }

  Future<String?> _readRaw() async {
    if (!_isAndroid) {
      return _memoryCache;
    }
    try {
      return await _channel
          .invokeMethod<String>('loadZeflowData', _key)
          .timeout(const Duration(seconds: 2), onTimeout: () => null);
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return _memoryCache;
    }
  }

  Future<void> _writeRaw(String value) async {
    _memoryCache = value;
    if (!_isAndroid) {
      return;
    }
    try {
      await _channel
          .invokeMethod<void>('saveZeflowData', {'key': _key, 'value': value})
          .timeout(const Duration(seconds: 2), onTimeout: () {});
    } on PlatformException {
      return;
    } on MissingPluginException {
      return;
    }
  }
}
