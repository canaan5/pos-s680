import 'package:json_annotation/json_annotation.dart';

part 'bill_fee_response.g.dart';

@JsonSerializable()
class BillFeeResponse {
  @JsonKey(name: 'service_type')
  final String serviceType;

  final double amount;
  final double fee;
  final double total;

  @JsonKey(name: 'fee_description')
  final String? feeDescription;

  const BillFeeResponse({
    required this.serviceType,
    required this.amount,
    required this.fee,
    required this.total,
    this.feeDescription,
  });

  factory BillFeeResponse.fromJson(Map<String, dynamic> json) =>
      _$BillFeeResponseFromJson(json);

  Map<String, dynamic> toJson() => _$BillFeeResponseToJson(this);
}
