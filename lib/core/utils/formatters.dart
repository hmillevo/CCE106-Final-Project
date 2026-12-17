import 'package:intl/intl.dart';
import '../constants/app_constants.dart';

/// Currency, date/time, and misc formatting helpers.
class Formatters {
  Formatters._();

  static final _currency = NumberFormat.currency(
    locale: 'en_PH',
    symbol: AppConstants.currencySymbol,
    decimalDigits: 2,
  );

  static final _dateTime = DateFormat('MMM d, yyyy  h:mm a');
  static final _dateOnly = DateFormat('MMM d, yyyy');
  static final _timeOnly = DateFormat('h:mm a');

  /// Formats a double as Philippine peso: ₱120.00
  static String peso(double amount) => _currency.format(amount);

  /// Formats a [DateTime] as "Nov 24, 2026  2:30 PM"
  static String dateTime(DateTime dt) => _dateTime.format(dt);

  /// Formats a [DateTime] as "Nov 24, 2026"
  static String dateOnly(DateTime dt) => _dateOnly.format(dt);

  /// Formats a [DateTime] as "2:30 PM"
  static String timeOnly(DateTime dt) => _timeOnly.format(dt);

  /// Formats a [DateTime] as a relative label: "Today", "Yesterday", or date.
  static String relativeDate(DateTime dt) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(dt.year, dt.month, dt.day);
    final diff = today.difference(target).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    return dateOnly(dt);
  }

  /// Formats a phone number for display: 0917 123 4567
  static String phone(String raw) {
    final digits = raw.replaceAll(RegExp(r'\D'), '');
    if (digits.length == 11) {
      return '${digits.substring(0, 4)} ${digits.substring(4, 7)} ${digits.substring(7)}';
    }
    return raw;
  }
}
