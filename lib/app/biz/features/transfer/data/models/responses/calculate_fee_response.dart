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

  factory CalculateFeeResponse.fromJson(Map<String, dynamic> json) =>
      _$CalculateFeeResponseFromJson(json);

  Map<String, dynamic> toJson() => _$CalculateFeeResponseToJson(this);
}
