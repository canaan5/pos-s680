import 'package:json_annotation/json_annotation.dart';

part 'electricity_purchase_request.g.dart';

@JsonSerializable()
class ElectricityPurchaseRequest {
  @JsonKey(name: 'meter')
  final String meterNumber;

  @JsonKey(name: 'disco')
  final String provider;

  @JsonKey(name: 'amount')
  final double amount;

  @JsonKey(name: 'vendType')
  final String meterType;

  final double? latitude;
  final double? longitude;

  @JsonKey(name: 'transaction_pin')
  final String transactionPin;

  ElectricityPurchaseRequest({
    required this.meterNumber,
    required this.provider,
    required this.amount,
    required this.meterType,
    required this.transactionPin,
    this.latitude,
    this.longitude,
  });

  factory ElectricityPurchaseRequest.fromJson(Map<String, dynamic> json) =>
      _$ElectricityPurchaseRequestFromJson(json);

  Map<String, dynamic> toJson() => _$ElectricityPurchaseRequestToJson(this);
}
