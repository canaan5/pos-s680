import 'package:json_annotation/json_annotation.dart';
import '../../models/data_plan.dart';

part 'data_plans_response.g.dart';

@JsonSerializable()
class DataPlansResponse {
  @JsonKey(name: 'dataplans')
  final List<DataPlan> plans;

  DataPlansResponse({required this.plans});

  factory DataPlansResponse.fromJson(Map<String, dynamic> json) =>
      _$DataPlansResponseFromJson(json);

  Map<String, dynamic> toJson() => _$DataPlansResponseToJson(this);
}
