import 'package:json_annotation/json_annotation.dart';

part 'tv_purchase_response.g.dart';

@JsonSerializable()
class TVPurchaseResponse {
  final String? id;
  final String? customerReference;
  final String? bankReference;
  final String? status;
  final String? message;
  final String? provider;
  final String? bouquetName;
  final double? amount;
  final String? smartCardNumber;
  final String? recipient;
  final String? createdAt;
  final List<Map<String, dynamic>>? timeline;

  TVPurchaseResponse({
    this.id,
    this.customerReference,
    this.bankReference,
    this.status,
    this.message,
    this.provider,
    this.bouquetName,
    this.amount,
    this.smartCardNumber,
    this.recipient,
    this.createdAt,
    this.timeline,
  });

  factory TVPurchaseResponse.fromJson(Map<String, dynamic> json) =>
      _$TVPurchaseResponseFromJson(json);

  Map<String, dynamic> toJson() => _$TVPurchaseResponseToJson(this);
}
