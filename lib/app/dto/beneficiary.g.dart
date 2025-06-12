// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'beneficiary.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$BeneficiaryDtoImpl _$$BeneficiaryDtoImplFromJson(Map<String, dynamic> json) =>
    _$BeneficiaryDtoImpl(
      service: json['service'] as String? ?? '',
      provider: json['provider'] as String? ?? '',
      name: json['name'] as String? ?? '',
      accountNumber: json['account_number'] as String? ?? '',
      accountNo: json['account_no'] as String? ?? '',
      bank: json['bank'] as String? ?? '',
      code: json['code'] as String? ?? '',
      recipient: json['recipient'] as String? ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      selected: json['selected'] as bool? ?? false,
    );

Map<String, dynamic> _$$BeneficiaryDtoImplToJson(
        _$BeneficiaryDtoImpl instance) =>
    <String, dynamic>{
      'service': instance.service,
      'provider': instance.provider,
      'name': instance.name,
      'account_number': instance.accountNumber,
      'account_no': instance.accountNo,
      'bank': instance.bank,
      'code': instance.code,
      'recipient': instance.recipient,
      'amount': instance.amount,
      'selected': instance.selected,
    };
