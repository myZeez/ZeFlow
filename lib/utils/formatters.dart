import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

String formatRupiah(int value) {
  final String digits = value.abs().toString();
  final StringBuffer result = StringBuffer();
  for (int i = 0; i < digits.length; i++) {
    final int remaining = digits.length - i;
    result.write(digits[i]);
    if (remaining > 1 && remaining % 3 == 1) {
      result.write('.');
    }
  }
  return '${value < 0 ? '-' : ''}Rp$result';
}

int parseRupiah(String value) {
  final digits = value.replaceAll(RegExp(r'[^0-9]'), '');
  if (digits.isEmpty) {
    return 0;
  }
  return int.parse(digits);
}

int defaultWeeklyLimit(int budget) {
  if (budget <= 0) {
    return 500000;
  }
  return math.max(1, (budget / 4).ceil());
}

String compactNumber(int value) {
  if (value >= 1000000) {
    return '${(value / 1000000).toStringAsFixed(value % 1000000 == 0 ? 0 : 1)}jt';
  }
  if (value >= 1000) {
    return '${(value / 1000).round()}rb';
  }
  return value.toString();
}

String shortDateTime(DateTime value) {
  final day = value.day.toString().padLeft(2, '0');
  final month = value.month.toString().padLeft(2, '0');
  final hour = value.hour.toString().padLeft(2, '0');
  final minute = value.minute.toString().padLeft(2, '0');
  return '$day/$month $hour:$minute';
}

Uint8List? decodeProfileImage(String? encoded) {
  if (encoded == null || encoded.isEmpty) {
    return null;
  }
  try {
    return base64Decode(encoded);
  } catch (_) {
    return null;
  }
}
