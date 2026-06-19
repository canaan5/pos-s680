// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'calculate_fee_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CalculateFeeResponse _$CalculateFeeResponseFromJson(
        Map<String, dynamic> json) =>
    CalculateFeeResponse(
      amount: (json['amount'] as num).toDouble(),
      fee: (json['fee'] as num).toDouble(),
      total: (json['total'] as num).toDouble(),
      feeDescription: json['fee_description'] as String?,
    );

Map<String, dynamic> _$CalculateFeeResponseToJson(
        CalculateFeeResponse instance) =>
    <String, dynamic>{
      'amount': instance.amount,
      'fee': instance.fee,
      'total': instance.total,
      'fee_description': instance.feeDescription,
    };
