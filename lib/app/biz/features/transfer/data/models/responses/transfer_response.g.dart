// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'transfer_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TransferResponse _$TransferResponseFromJson(Map<String, dynamic> json) =>
    TransferResponse(
      transactionReference: json['transaction_reference'] as String,
      status: json['status'] as String,
      amount: (json['amount'] as num).toDouble(),
      fee: (json['fee'] as num).toDouble(),
      recipientName: json['recipient_name'] as String,
      recipientAccount: json['recipient_account'] as String,
      createdAt: json['created_at'] as String,
    );

Map<String, dynamic> _$TransferResponseToJson(TransferResponse instance) =>
    <String, dynamic>{
      'transaction_reference': instance.transactionReference,
      'status': instance.status,
      'amount': instance.amount,
      'fee': instance.fee,
      'recipient_name': instance.recipientName,
      'recipient_account': instance.recipientAccount,
      'created_at': instance.createdAt,
    };
