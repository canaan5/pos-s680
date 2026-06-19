import 'package:json_annotation/json_annotation.dart';

part 'electricity_purchase_response.g.dart';

@JsonSerializable()
class ElectricityPurchaseResponse {
  final String? id;
  final String? customerReference;
  final String? bankReference;
  final String? status;
  final String? message;
  @JsonKey(name: 'assetProvider')
  final String? provider;

  @JsonKey(fromJson: _parseDouble)
  final double? amount;

  final String? meterNumber;
  final String? token;
  final String? units;
  final String? address;

  @JsonKey(name: 'purchaseDate')
  final String? createdAt;

  ElectricityPurchaseResponse({
    this.id,
    this.customerReference,
    this.bankReference,
    this.status,
    this.message,
    this.provider,
    this.amount,
    this.meterNumber,
    this.token,
    this.units,
    this.address,
    this.createdAt,
    this.timeline,
  });

  final List<dynamic>? timeline;

  factory ElectricityPurchaseResponse.fromJson(Map<String, dynamic> json) =>
      _$ElectricityPurchaseResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ElectricityPurchaseResponseToJson(this);

  static double? _parseDouble(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }
}
