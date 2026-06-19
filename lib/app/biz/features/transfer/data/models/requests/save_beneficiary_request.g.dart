// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'save_beneficiary_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SaveBeneficiaryRequest _$SaveBeneficiaryRequestFromJson(
        Map<String, dynamic> json) =>
    SaveBeneficiaryRequest(
      accountNumber: json['account_number'] as String,
      accountName: json['account_name'] as String,
      bankName: json['bank_name'] as String,
      bankCode: json['bank_code'] as String,
      nickname: json['nickname'] as String?,
    );

Map<String, dynamic> _$SaveBeneficiaryRequestToJson(
        SaveBeneficiaryRequest instance) =>
    <String, dynamic>{
      'account_number': instance.accountNumber,
      'account_name': instance.accountName,
      'bank_name': instance.bankName,
      'bank_code': instance.bankCode,
      'nickname': instance.nickname,
    };
