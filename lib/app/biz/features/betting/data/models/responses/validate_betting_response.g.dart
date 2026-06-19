// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'validate_betting_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ValidateBettingResponse _$ValidateBettingResponseFromJson(
        Map<String, dynamic> json) =>
    ValidateBettingResponse(
      customerName: json['accountName'] as String,
      customerId: json['customerId'] as String,
      provider: json['provider'] as String?,
    );

Map<String, dynamic> _$ValidateBettingResponseToJson(
        ValidateBettingResponse instance) =>
    <String, dynamic>{
      'accountName': instance.customerName,
      'customerId': instance.customerId,
      'provider': instance.provider,
    };
