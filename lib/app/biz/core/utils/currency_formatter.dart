import 'package:decimal/decimal.dart';

/// Formats Naira amounts for display, always showing 2 decimal places (kobo).
///
/// Amounts are formatted through [Decimal] rather than `double`, so values that
/// arrive from the API as decimal strings (balances, transaction amounts) never
/// lose precision on their way to the screen. 1 Naira = 100 kobo.
class CurrencyFormatter {
  /// Formats with the Naira symbol, e.g. "₦ 1,250.50".
  static String format(dynamic amount) {
    return '₦ ${_formatGrouped(_toDecimal(amount))}';
  }

  /// Formats without a symbol, e.g. "1,250.50".
  static String formatNoSymbol(dynamic amount) {
    return _formatGrouped(_toDecimal(amount));
  }

  /// Coerces any supported amount representation into an exact [Decimal].
  static Decimal _toDecimal(dynamic amount) {
    if (amount == null) return Decimal.zero;
    if (amount is Decimal) return amount;
    if (amount is int) return Decimal.fromInt(amount);
    if (amount is String) {
      final cleaned = amount.replaceAll(',', '').replaceAll(' ', '').trim();
      return Decimal.tryParse(cleaned) ?? Decimal.zero;
    }
    if (amount is double) {
      // Round-trip through the shortest decimal representation — exact for the
      // ≤2dp money values we deal with.
      return Decimal.tryParse(amount.toString()) ?? Decimal.zero;
    }
    return Decimal.zero;
  }

  /// Renders a decimal as a grouped, fixed-2dp string: 1234567.8 -> "1,234,567.80".
  static String _formatGrouped(Decimal value) {
    final negative = value < Decimal.zero;
    final fixed = value.abs().toStringAsFixed(2);
    final dot = fixed.indexOf('.');
    final intPart = fixed.substring(0, dot);
    final fracPart = fixed.substring(dot + 1);
    return '${negative ? '-' : ''}${_group(intPart)}.$fracPart';
  }

  /// Inserts thousands separators into a run of digits.
  static String _group(String digits) {
    final buf = StringBuffer();
    final len = digits.length;
    for (var i = 0; i < len; i++) {
      if (i > 0 && (len - i) % 3 == 0) buf.write(',');
      buf.write(digits[i]);
    }
    return buf.toString();
  }
}
