// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bill_fee_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BillFeeResponse _$BillFeeResponseFromJson(Map<String, dynamic> json) =>
    BillFeeResponse(
      serviceType: json['service_type'] as String,
      amount: (json['amount'] as num).toDouble(),
      fee: (json['fee'] as num).toDouble(),
      total: (json['total'] as num).toDouble(),
      feeDescription: json['fee_description'] as String?,
    );

Map<String, dynamic> _$BillFeeResponseToJson(BillFeeResponse instance) =>
    <String, dynamic>{
      'service_type': instance.serviceType,
      'amount': instance.amount,
      'fee': instance.fee,
      'total': instance.total,
      'fee_description': instance.feeDescription,
    };
