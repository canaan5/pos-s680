// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'electricity_provider_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ElectricityProviderResponse _$ElectricityProviderResponseFromJson(
        Map<String, dynamic> json) =>
    ElectricityProviderResponse(
      providers: (json['data'] as List<dynamic>?)
              ?.map((e) =>
                  ElectricityProvider.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      status: json['status'] as String? ?? 'success',
      message: json['message'] as String? ?? '',
    );

Map<String, dynamic> _$ElectricityProviderResponseToJson(
        ElectricityProviderResponse instance) =>
    <String, dynamic>{
      'data': instance.providers,
      'status': instance.status,
      'message': instance.message,
    };

ElectricityProvider _$ElectricityProviderFromJson(Map<String, dynamic> json) =>
    ElectricityProvider(
      code: json['code'] as String,
      name: json['name'] as String,
    );

Map<String, dynamic> _$ElectricityProviderToJson(
        ElectricityProvider instance) =>
    <String, dynamic>{
      'code': instance.code,
      'name': instance.name,
    };
