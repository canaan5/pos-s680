// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'validate_meter_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ValidateMeterRequest _$ValidateMeterRequestFromJson(
        Map<String, dynamic> json) =>
    ValidateMeterRequest(
      meterNumber: json['meter'] as String,
      provider: json['disco'] as String,
      meterType: json['vendType'] as String,
    );

Map<String, dynamic> _$ValidateMeterRequestToJson(
        ValidateMeterRequest instance) =>
    <String, dynamic>{
      'meter': instance.meterNumber,
      'disco': instance.provider,
      'vendType': instance.meterType,
    };
