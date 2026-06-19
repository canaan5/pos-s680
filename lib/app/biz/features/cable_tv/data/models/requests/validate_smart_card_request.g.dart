// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'validate_smart_card_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ValidateSmartCardRequest _$ValidateSmartCardRequestFromJson(
        Map<String, dynamic> json) =>
    ValidateSmartCardRequest(
      smartCardNumber: json['smartCardNumber'] as String,
      provider: json['provider'] as String,
    );

Map<String, dynamic> _$ValidateSmartCardRequestToJson(
        ValidateSmartCardRequest instance) =>
    <String, dynamic>{
      'smartCardNumber': instance.smartCardNumber,
      'provider': instance.provider,
    };
