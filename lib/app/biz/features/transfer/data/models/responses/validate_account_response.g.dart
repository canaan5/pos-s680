// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'validate_account_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ValidateAccountResponse _$ValidateAccountResponseFromJson(
        Map<String, dynamic> json) =>
    ValidateAccountResponse(
      accountNumber: json['account_number'] as String,
      accountName: json['account_name'] as String,
      bankCode: json['bank_code'] as String,
      bankName: json['bank_name'] as String,
      nameEnquiryRef: json['name_enquiry_ref'] as String?,
    );

Map<String, dynamic> _$ValidateAccountResponseToJson(
        ValidateAccountResponse instance) =>
    <String, dynamic>{
      'account_number': instance.accountNumber,
      'account_name': instance.accountName,
      'bank_code': instance.bankCode,
      'bank_name': instance.bankName,
      'name_enquiry_ref': instance.nameEnquiryRef,
    };
