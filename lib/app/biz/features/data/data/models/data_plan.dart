import 'package:json_annotation/json_annotation.dart';

part 'data_plan.g.dart';

@JsonSerializable()
class DataPlan {
  @JsonKey(name: 'tariff_type_id', fromJson: _stringFromDynamic)
  final String id;

  @JsonKey(name: 'name')
  final String name;

  @JsonKey(name: 'price', fromJson: _doubleFromDynamic)
  final double amount;

  @JsonKey(name: 'validity')
  final String duration;

  @JsonKey(name: 'category')
  final String provider;

  // Derived property, since API returns name like "1GB Daily"
  String get dataAmount => name;

  DataPlan({
    required this.id,
    required this.name,
    required this.amount,
    required this.duration,
    required this.provider,
  });

  factory DataPlan.fromJson(Map<String, dynamic> json) =>
      _$DataPlanFromJson(json);

  Map<String, dynamic> toJson() => _$DataPlanToJson(this);
}

String _stringFromDynamic(dynamic value) => value.toString();

double _doubleFromDynamic(dynamic value) {
  if (value is int) return value.toDouble();
  if (value is double) return value;
  if (value is String) return double.tryParse(value) ?? 0.0;
  return 0.0;
}
