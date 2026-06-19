import 'package:json_annotation/json_annotation.dart';

part 'airtime_purchase_response.g.dart';

@JsonSerializable()
class AirtimePurchaseResponse {
  final String? id;
  final String? customerReference;
  final String? bankReference;
  final String? status;
  final String? message;
  final String? provider;
  final double? amount;
  final String? recipient;
  final String? createdAt;
  final List<Map<String, dynamic>>? timeline;

  AirtimePurchaseResponse({
    this.id,
    this.customerReference,
    this.bankReference,
    this.status,
    this.message,
    this.provider,
    this.amount,
    this.recipient,
    this.createdAt,
    this.timeline,
  });

  factory AirtimePurchaseResponse.fromJson(Map<String, dynamic> json) =>
      _$AirtimePurchaseResponseFromJson(json);

  Map<String, dynamic> toJson() => _$AirtimePurchaseResponseToJson(this);
}
