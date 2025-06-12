// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'fee.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$FeeModelImpl _$$FeeModelImplFromJson(Map<String, dynamic> json) =>
    _$FeeModelImpl(
      service: json['service'] as String? ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      amountType: json['amount_type'] as String? ?? '',
      cap: (json['cap'] as num?)?.toDouble() ?? 0,
      minAmount: (json['min_amount'] as num?)?.toDouble() ?? 0,
      maxAmount: (json['max_amount'] as num?)?.toDouble() ?? 0,
    );

Map<String, dynamic> _$$FeeModelImplToJson(_$FeeModelImpl instance) =>
    <String, dynamic>{
      'service': instance.service,
      'amount': instance.amount,
      'amount_type': instance.amountType,
      'cap': instance.cap,
      'min_amount': instance.minAmount,
      'max_amount': instance.maxAmount,
    };
