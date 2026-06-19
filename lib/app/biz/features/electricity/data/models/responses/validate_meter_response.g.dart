// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'validate_meter_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ValidateMeterResponse _$ValidateMeterResponseFromJson(
        Map<String, dynamic> json) =>
    ValidateMeterResponse(
      customerName: json['accountName'] as String,
      meterNumber: json['meterNumber'] as String,
      minimumAmountPayable: (json['minimumAmountPayable'] as num?)?.toDouble(),
    );

Map<String, dynamic> _$ValidateMeterResponseToJson(
        ValidateMeterResponse instance) =>
    <String, dynamic>{
      'accountName': instance.customerName,
      'meterNumber': instance.meterNumber,
      'minimumAmountPayable': instance.minimumAmountPayable,
    };
