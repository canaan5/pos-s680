import 'package:json_annotation/json_annotation.dart';

part 'data_purchase_response.g.dart';

@JsonSerializable()
class DataPurchaseResponse {
  final String? id;
  final String? customerReference;
  final String? bankReference;
  final String? status;
  final String? message;
  final String? provider;
  final String? planName;
  final double? amount;
  final String? recipient;
  final String? createdAt;
  final List<Map<String, dynamic>>? timeline;

  DataPurchaseResponse({
    this.id,
    this.customerReference,
    this.bankReference,
    this.status,
    this.message,
    this.provider,
    this.planName,
    this.amount,
    this.recipient,
    this.createdAt,
    this.timeline,
  });

  factory DataPurchaseResponse.fromJson(Map<String, dynamic> json) =>
      _$DataPurchaseResponseFromJson(json);

  Map<String, dynamic> toJson() => _$DataPurchaseResponseToJson(this);
}
