// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'validate_account_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ValidateAccountRequest _$ValidateAccountRequestFromJson(
        Map<String, dynamic> json) =>
    ValidateAccountRequest(
      accountNumber: json['account_number'] as String,
      bankCode: json['bank_code'] as String,
    );

Map<String, dynamic> _$ValidateAccountRequestToJson(
        ValidateAccountRequest instance) =>
    <String, dynamic>{
      'account_number': instance.accountNumber,
      'bank_code': instance.bankCode,
    };
