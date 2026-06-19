// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'validate_betting_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ValidateBettingRequest _$ValidateBettingRequestFromJson(
        Map<String, dynamic> json) =>
    ValidateBettingRequest(
      customerId: json['customerId'] as String,
      provider: json['provider'] as String,
    );

Map<String, dynamic> _$ValidateBettingRequestToJson(
        ValidateBettingRequest instance) =>
    <String, dynamic>{
      'customerId': instance.customerId,
      'provider': instance.provider,
    };
