import 'package:json_annotation/json_annotation.dart';

part 'calculate_fee_request.g.dart';

@JsonSerializable()
class CalculateFeeRequest {
  final double amount;
  final String currency;

  @JsonKey(name: 'bank_code')
  final String bankCode;

  const CalculateFeeRequest({
    required this.amount,
    required this.currency,
    required this.bankCode,
  });

  factory CalculateFeeRequest.fromJson(Map<String, dynamic> json) =>
      _$CalculateFeeRequestFromJson(json);

  Map<String, dynamic> toJson() => _$CalculateFeeRequestToJson(this);
}
