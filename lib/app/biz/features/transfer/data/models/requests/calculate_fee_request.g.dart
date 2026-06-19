// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'calculate_fee_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CalculateFeeRequest _$CalculateFeeRequestFromJson(Map<String, dynamic> json) =>
    CalculateFeeRequest(
      amount: (json['amount'] as num).toDouble(),
      currency: json['currency'] as String,
      bankCode: json['bank_code'] as String,
    );

Map<String, dynamic> _$CalculateFeeRequestToJson(
        CalculateFeeRequest instance) =>
    <String, dynamic>{
      'amount': instance.amount,
      'currency': instance.currency,
      'bank_code': instance.bankCode,
    };
