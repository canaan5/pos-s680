// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'packages_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$PackagesDtoImpl _$$PackagesDtoImplFromJson(Map<String, dynamic> json) =>
    _$PackagesDtoImpl(
      name: json['name'] as String? ?? '',
      code: json['code'] as String? ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      validity: json['validity'] as String? ?? '',
    );

Map<String, dynamic> _$$PackagesDtoImplToJson(_$PackagesDtoImpl instance) =>
    <String, dynamic>{
      'name': instance.name,
      'code': instance.code,
      'amount': instance.amount,
      'validity': instance.validity,
    };
