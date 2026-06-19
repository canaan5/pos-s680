// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'account_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AccountResponse _$AccountResponseFromJson(Map<String, dynamic> json) =>
    AccountResponse(
      id: json['id'] as String,
      accountNumber: json['account_number'] as String,
      accountName: json['account_name'] as String,
      availableBalance: json['available_balance'] as String,
      currency: json['currency'] as String,
      status: json['status'] as String,
      isDefault: json['is_default'] as bool,
    );

Map<String, dynamic> _$AccountResponseToJson(AccountResponse instance) =>
    <String, dynamic>{
      'id': instance.id,
      'account_number': instance.accountNumber,
      'account_name': instance.accountName,
      'available_balance': instance.availableBalance,
      'currency': instance.currency,
      'status': instance.status,
      'is_default': instance.isDefault,
    };
