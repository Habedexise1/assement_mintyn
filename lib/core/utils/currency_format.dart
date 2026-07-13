import 'package:intl/intl.dart';

abstract final class CurrencyFormat {
  static String amount(num value, {bool showSign = false}) {
    final abs = value.abs();
    final formatted = NumberFormat('#,##0').format(abs);
    if (!showSign) return '$formatted\$';
    final sign = value >= 0 ? '+ ' : '- ';
    return '$sign$formatted';
  }

  static String dollars(num value) => '${NumberFormat('#,##0').format(value)}\$';

  static String chartTooltip(num value) =>
      '\$${NumberFormat('#,###').format(value)}';
}
