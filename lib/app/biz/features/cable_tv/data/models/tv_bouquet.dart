import 'package:json_annotation/json_annotation.dart';

part 'tv_bouquet.g.dart';

@JsonSerializable()
class TVBouquet {
  @JsonKey(name: 'productKey')
  final String code;

  @JsonKey(name: 'name')
  final String name;

  @JsonKey(name: 'amount', fromJson: _doubleFromDynamic)
  final double amount;

  @JsonKey(name: 'currency')
  final String? currency;

  // Helper to match DataPlan structure where applicable
  String get id => code;

  TVBouquet({
    required this.code,
    required this.name,
    required this.amount,
    this.currency,
  });

  factory TVBouquet.fromJson(Map<String, dynamic> json) =>
      _$TVBouquetFromJson(json);

  Map<String, dynamic> toJson() => _$TVBouquetToJson(this);
}

double _doubleFromDynamic(dynamic value) {
  if (value is int) return value.toDouble();
  if (value is double) return value;
  if (value is String) return double.tryParse(value) ?? 0.0;
  return 0.0;
}
