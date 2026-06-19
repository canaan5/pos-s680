// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tv_providers_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TVProvidersResponse _$TVProvidersResponseFromJson(Map<String, dynamic> json) =>
    TVProvidersResponse(
      providers: (json['data'] as List<dynamic>?)
              ?.map((e) => TVProvider.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$TVProvidersResponseToJson(
        TVProvidersResponse instance) =>
    <String, dynamic>{
      'data': instance.providers,
    };

TVProvider _$TVProviderFromJson(Map<String, dynamic> json) => TVProvider(
      code: json['code'] as String,
      name: json['name'] as String,
    );

Map<String, dynamic> _$TVProviderToJson(TVProvider instance) =>
    <String, dynamic>{
      'code': instance.code,
      'name': instance.name,
    };
