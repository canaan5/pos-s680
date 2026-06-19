// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'betting_provider_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Map<String, dynamic> _$BettingProviderResponseToJson(
        BettingProviderResponse instance) =>
    <String, dynamic>{
      'data': instance.providers,
      'status': instance.status,
      'message': instance.message,
    };

BettingProvider _$BettingProviderFromJson(Map<String, dynamic> json) =>
    BettingProvider(
      code: json['code'] as String,
      name: json['name'] as String,
    );

Map<String, dynamic> _$BettingProviderToJson(BettingProvider instance) =>
    <String, dynamic>{
      'code': instance.code,
      'name': instance.name,
    };
