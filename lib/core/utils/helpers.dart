import 'dart:math';
import '../constants/app_constants.dart';

/// General-purpose utility helpers.
class Helpers {
  Helpers._();

  static final _random = Random();

  /// Generates a pickup code like "PK-4821".
  static String generatePickupCode() {
    final digits = _random.nextInt(pow(10, AppConstants.pickupCodeLength).toInt());
    return '${AppConstants.pickupCodePrefix}-${digits.toString().padLeft(AppConstants.pickupCodeLength, '0')}';
  }

  /// Generates a simple order ID for local/mock use: "ORD-20261124-0042".
  static String generateOrderId() {
    final now = DateTime.now();
    final date =
        '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}';
    final suffix = _random.nextInt(9999).toString().padLeft(4, '0');
    return 'ORD-$date-$suffix';
  }

  /// Generates a mock e-wallet reference number: "GC-20261208-4821" or "MY-...".
  static String generatePaymentReference(PaymentMethod method) {
    final prefix = method == PaymentMethod.gcash ? 'GC' : 'MY';
    final now = DateTime.now();
    final date =
        '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}';
    final suffix = _random.nextInt(10000).toString().padLeft(4, '0');
    return '$prefix-$date-$suffix';
  }

  /// Clamps an [int] between [min] and [max].
  static int clampInt(int value, int min, int max) {
    if (value < min) return min;
    if (value > max) return max;
    return value;
  }

  /// Returns initials for a display name (e.g. "John Doe" → "JD").
  static String initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return '';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  /// Capitalises the first letter of every word.
  static String titleCase(String text) {
    return text
        .split(' ')
        .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1).toLowerCase()}')
        .join(' ');
  }
}
