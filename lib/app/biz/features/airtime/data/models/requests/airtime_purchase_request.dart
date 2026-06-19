import 'package:json_annotation/json_annotation.dart';

part 'airtime_purchase_request.g.dart';

@JsonSerializable()
class AirtimePurchaseRequest {
  final String phoneNumber;
  final String networkProvider;
  final double amount;
  final String? customerReference;
  final double? latitude;
  final double? longitude;

  @JsonKey(name: 'transaction_pin')
  final String transactionPin;

  AirtimePurchaseRequest({
    required this.phoneNumber,
    required this.networkProvider,
    required this.amount,
    required this.transactionPin,
    this.customerReference,
    this.latitude,
    this.longitude,
  });

  factory AirtimePurchaseRequest.fromJson(Map<String, dynamic> json) =>
      _$AirtimePurchaseRequestFromJson(json);

  Map<String, dynamic> toJson() => _$AirtimePurchaseRequestToJson(this);
}
