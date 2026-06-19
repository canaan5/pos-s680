import 'package:json_annotation/json_annotation.dart';

part 'calculate_fee_response.g.dart';

@JsonSerializable()
class CalculateFeeResponse {
  final double amount;
  final double fee;
  final double total;

  @JsonKey(name: 'fee_description')
  final String? feeDescription;

  const CalculateFeeResponse({
    required this.amount,
    required this.fee,
    required this.total,
    this.feeDescription,
  });

  /// The backend returns `amount`/`fee`/`total` as strings (e.g. "50"), so
  /// coerce to num before the generated parser casts to double — otherwise a
  /// fee lookup throws and the confirm sheet shows ₦0.
  factory CalculateFeeResponse.fromJson(Map<String, dynamic> json) =>
      _$CalculateFeeResponseFromJson({
        'amount': _toNum(json['amount']),
        'fee': _toNum(json['fee']),
        'total': _toNum(json['total']),
        'fee_description': json['fee_description'],
      });

  static num _toNum(dynamic value) {
    if (value is num) return value;
    return num.tryParse(value?.toString() ?? '') ?? 0;
  }

  Map<String, dynamic> toJson() => _$CalculateFeeResponseToJson(this);
}
