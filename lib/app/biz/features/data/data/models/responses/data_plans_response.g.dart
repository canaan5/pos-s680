// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'data_plans_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DataPlansResponse _$DataPlansResponseFromJson(Map<String, dynamic> json) =>
    DataPlansResponse(
      plans: (json['dataplans'] as List<dynamic>)
          .map((e) => DataPlan.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$DataPlansResponseToJson(DataPlansResponse instance) =>
    <String, dynamic>{
      'dataplans': instance.plans,
    };
