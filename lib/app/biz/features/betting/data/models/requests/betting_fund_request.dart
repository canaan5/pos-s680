import 'package:json_annotation/json_annotation.dart';

part 'betting_fund_request.g.dart';

@JsonSerializable()
class BettingFundRequest {
  @JsonKey(name: 'customerId')
  final String customerId;

  @JsonKey(name: 'provider')
  final String provider;

  @JsonKey(name: 'amount')
  final double amount;

  @JsonKey(name: 'customerReference')
  final String? customerReference;

  final double? latitude;
  final double? longitude;

  @JsonKey(name: 'transaction_pin')
  final String transactionPin;

  BettingFundRequest({
    required this.customerId,
    required this.provider,
    required this.amount,
    required this.transactionPin,
    this.customerReference,
    this.latitude,
    this.longitude,
  });

  factory BettingFundRequest.fromJson(Map<String, dynamic> json) =>
      _$BettingFundRequestFromJson(json);

  Map<String, dynamic> toJson() => _$BettingFundRequestToJson(this);
}
