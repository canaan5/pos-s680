// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'service_provider.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$ServiceProviderDtoImpl _$$ServiceProviderDtoImplFromJson(
        Map<String, dynamic> json) =>
    _$ServiceProviderDtoImpl(
      name: json['name'] as String? ?? '',
      service: json['service'] as String? ?? '',
      slug: json['slug'] as String? ?? '',
      logo: json['logo'] as String? ?? '',
      minAmount: (json['minAmount'] as num?)?.toDouble() ?? 0,
      maxAmount: (json['maxAmount'] as num?)?.toDouble() ?? 0,
    );

Map<String, dynamic> _$$ServiceProviderDtoImplToJson(
        _$ServiceProviderDtoImpl instance) =>
    <String, dynamic>{
      'name': instance.name,
      'service': instance.service,
      'slug': instance.slug,
      'logo': instance.logo,
      'minAmount': instance.minAmount,
      'maxAmount': instance.maxAmount,
    };
