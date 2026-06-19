import 'package:json_annotation/json_annotation.dart';

part 'tv_purchase_request.g.dart';

@JsonSerializable()
class TVPurchaseRequest {
  @JsonKey(name: 'smartCardNumber')
  final String smartCardNumber;

  @JsonKey(name: 'provider')
  final String provider;

  @JsonKey(name: 'bouquetProductKey')
  final String bouquetProductKey;

  @JsonKey(name: 'requestId')
  final String requestId;

  @JsonKey(name: 'customerReference')
  final String customerReference;

  final double? latitude;
  final double? longitude;

  @JsonKey(name: 'transaction_pin')
  final String transactionPin;

  TVPurchaseRequest({
    required this.smartCardNumber,
    required this.provider,
    required this.bouquetProductKey,
    required this.requestId,
    required this.customerReference,
    required this.transactionPin,
    this.latitude,
    this.longitude,
  });

  factory TVPurchaseRequest.fromJson(Map<String, dynamic> json) =>
      _$TVPurchaseRequestFromJson(json);

  Map<String, dynamic> toJson() => _$TVPurchaseRequestToJson(this);
}
