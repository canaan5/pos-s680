import 'package:decimal/decimal.dart';
import 'package:flutter/services.dart';

/// Money input utilities — the single place that defines how a user types an
/// amount in Naira and how it is serialised for the API.
///
/// Money is NEVER held as a `double`: amounts are parsed to [Decimal] and sent
/// over the wire as a fixed 2-decimal string ("1250.50"), so kobo are exact end
/// to end. 1 Naira = 100 kobo, so we allow at most 2 decimal places.

/// Keyboard for amount fields — numeric with a decimal point.
const TextInputType moneyKeyboardType =
    TextInputType.numberWithOptions(decimal: true);

/// Rejects any edit that isn't a valid partial money value: digits with at
/// most one dot and at most two fractional digits (kobo). Empty is allowed so
/// the field can be cleared. This is what lets users actually enter kobo while
/// blocking sub-kobo precision and stray characters.
class MoneyTextInputFormatter extends TextInputFormatter {
  MoneyTextInputFormatter();

  static final RegExp _allowed = RegExp(r'^\d*(\.\d{0,2})?$');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text;
    if (text.isEmpty || _allowed.hasMatch(text)) {
      return newValue;
    }
    // Reject the edit — keep the previous valid value.
    return oldValue;
  }
}

/// The input formatters every amount field should use.
List<TextInputFormatter> moneyInputFormatters() => <TextInputFormatter>[
      MoneyTextInputFormatter(),
    ];

/// Parses raw field text (which may contain grouping commas/spaces) into a
/// [Decimal]. Returns null when the field is empty or not a valid number.
Decimal? parseMoney(String? raw) {
  if (raw == null) return null;
  final cleaned = raw.replaceAll(',', '').replaceAll(' ', '').trim();
  if (cleaned.isEmpty) return null;
  return Decimal.tryParse(cleaned);
}

/// Serialises a [Decimal] amount for the API as a fixed 2-decimal string.
/// e.g. Decimal 1250.5 -> "1250.50". The backend's money type accepts this
/// (and bare decimals) and stores exact kobo.
String moneyToApiString(Decimal amount) => amount.toStringAsFixed(2);

/// Convenience: parse field text straight to the API string, or null if blank.
String? moneyFieldToApiString(String? raw) {
  final d = parseMoney(raw);
  return d == null ? null : moneyToApiString(d);
}
