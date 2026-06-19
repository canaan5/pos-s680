// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'data_plan.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DataPlan _$DataPlanFromJson(Map<String, dynamic> json) => DataPlan(
      id: _stringFromDynamic(json['tariff_type_id']),
      name: json['name'] as String,
      amount: _doubleFromDynamic(json['price']),
      duration: json['validity'] as String,
      provider: json['category'] as String,
    );

Map<String, dynamic> _$DataPlanToJson(DataPlan instance) => <String, dynamic>{
      'tariff_type_id': instance.id,
      'name': instance.name,
      'price': instance.amount,
      'validity': instance.duration,
      'category': instance.provider,
    };
