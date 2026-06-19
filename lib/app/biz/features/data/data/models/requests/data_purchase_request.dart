import 'package:json_annotation/json_annotation.dart';

part 'data_purchase_request.g.dart';

@JsonSerializable()
class DataPurchaseRequest {
  final String phoneNumber;
  final String networkProvider;
  final String tariffId; // Renamed from planId to match backend
  final double amount;
  final String? customerReference;
  final double? latitude;
  final double? longitude;

  @JsonKey(name: 'transaction_pin')
  final String transactionPin;

  DataPurchaseRequest({
    required this.phoneNumber,
    required this.networkProvider,
    required this.tariffId,
    required this.amount,
    required this.transactionPin,
    this.customerReference,
    this.latitude,
    this.longitude,
  });

  factory DataPurchaseRequest.fromJson(Map<String, dynamic> json) =>
      _$DataPurchaseRequestFromJson(json);

  Map<String, dynamic> toJson() => _$DataPurchaseRequestToJson(this);
}
