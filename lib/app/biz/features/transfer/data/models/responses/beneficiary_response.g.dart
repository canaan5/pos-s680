// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'beneficiary_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BeneficiaryResponse _$BeneficiaryResponseFromJson(Map<String, dynamic> json) =>
    BeneficiaryResponse(
      id: json['id'] as String,
      accountNumber: json['account_number'] as String,
      accountName: json['account_name'] as String,
      bankName: json['bank_name'] as String,
      bankCode: json['bank_code'] as String,
      lastTransferDate: json['last_transfer_date'] as String,
      totalTransfers: (json['total_transfers'] as num).toInt(),
      avatarUrl: json['avatar_url'] as String?,
    );

Map<String, dynamic> _$BeneficiaryResponseToJson(
        BeneficiaryResponse instance) =>
    <String, dynamic>{
      'id': instance.id,
      'account_number': instance.accountNumber,
      'account_name': instance.accountName,
      'bank_name': instance.bankName,
      'bank_code': instance.bankCode,
      'last_transfer_date': instance.lastTransferDate,
      'total_transfers': instance.totalTransfers,
      'avatar_url': instance.avatarUrl,
    };
