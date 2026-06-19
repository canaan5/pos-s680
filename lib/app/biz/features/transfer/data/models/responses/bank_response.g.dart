// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bank_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BankResponse _$BankResponseFromJson(Map<String, dynamic> json) => BankResponse(
      code: json['code'] as String,
      name: json['name'] as String,
      logoUrl: json['logo_url'] as String?,
      isActive: json['is_active'] as bool,
      supportsNip: json['supports_nip'] as bool? ?? true,
    );

Map<String, dynamic> _$BankResponseToJson(BankResponse instance) =>
    <String, dynamic>{
      'code': instance.code,
      'name': instance.name,
      'logo_url': instance.logoUrl,
      'is_active': instance.isActive,
      'supports_nip': instance.supportsNip,
    };
