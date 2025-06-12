// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'wallet-transaction.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$WalletTransactionModelImpl _$$WalletTransactionModelImplFromJson(
        Map<String, dynamic> json) =>
    _$WalletTransactionModelImpl(
      service: json['service'] as String? ?? '',
      reference: json['reference'] as String? ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      prevBalance: (json['prev_balance'] as num?)?.toDouble() ?? 0,
      newBalance: (json['new_balance'] as num?)?.toDouble() ?? 0,
      status: json['status'] as String? ?? '',
      action: json['action'] as String? ?? '',
      type: json['type'] as String? ?? '',
      info: json['info'] as String? ?? '',
      createdAt: json['created_at'] as String? ?? '',
    );

Map<String, dynamic> _$$WalletTransactionModelImplToJson(
        _$WalletTransactionModelImpl instance) =>
    <String, dynamic>{
      'service': instance.service,
      'reference': instance.reference,
      'amount': instance.amount,
      'prev_balance': instance.prevBalance,
      'new_balance': instance.newBalance,
      'status': instance.status,
      'action': instance.action,
      'type': instance.type,
      'info': instance.info,
      'created_at': instance.createdAt,
    };
