// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'transaction.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$TransactionModelImpl _$$TransactionModelImplFromJson(
        Map<String, dynamic> json) =>
    _$TransactionModelImpl(
      service: ServiceModel.fromJson(json['service'] as Map<String, dynamic>),
      provider: json['provider'] as String? ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      charge: (json['charge'] as num?)?.toDouble() ?? 0,
      totalAmount: (json['total_amount'] as num?)?.toDouble() ?? 0,
      reference: json['reference'] as String? ?? '',
      stan: json['stan'] as String? ?? '',
      status: json['status'] as String? ?? '',
      info: json['info'] as String? ?? '',
      recipient: json['recipient'] as String? ?? '',
      bankName: json['bank_name'] as String? ?? '',
      accountName: json['account_name'] as String? ?? '',
      address: json['address'] as String? ?? '',
      powerToken: json['power_token'] as String? ?? '',
      meta: json['meta'] as Map<String, dynamic>? ?? const {},
      createdAt: json['created_at'] as String? ?? '',
      responseCode: json['response_code'] as String? ?? '',
      responseMsg: json['response_msg'] as String? ?? '',
    );

Map<String, dynamic> _$$TransactionModelImplToJson(
        _$TransactionModelImpl instance) =>
    <String, dynamic>{
      'service': instance.service,
      'provider': instance.provider,
      'amount': instance.amount,
      'charge': instance.charge,
      'total_amount': instance.totalAmount,
      'reference': instance.reference,
      'stan': instance.stan,
      'status': instance.status,
      'info': instance.info,
      'recipient': instance.recipient,
      'bank_name': instance.bankName,
      'account_name': instance.accountName,
      'address': instance.address,
      'power_token': instance.powerToken,
      'meta': instance.meta,
      'created_at': instance.createdAt,
      'response_code': instance.responseCode,
      'response_msg': instance.responseMsg,
    };
