// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'transfer_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TransferRequest _$TransferRequestFromJson(Map<String, dynamic> json) =>
    TransferRequest(
      sourceAccountId: json['source_account_id'] as String,
      destinationAccountNumber: json['destination_account_number'] as String,
      destinationBankCode: json['destination_bank_code'] as String,
      amount: (json['amount'] as num).toDouble(),
      currency: json['currency'] as String,
      note: json['note'] as String?,
      transactionPin: json['transaction_pin'] as String,
    );

Map<String, dynamic> _$TransferRequestToJson(TransferRequest instance) =>
    <String, dynamic>{
      'source_account_id': instance.sourceAccountId,
      'destination_account_number': instance.destinationAccountNumber,
      'destination_bank_code': instance.destinationBankCode,
      'amount': instance.amount,
      'currency': instance.currency,
      'note': instance.note,
      'transaction_pin': instance.transactionPin,
    };
