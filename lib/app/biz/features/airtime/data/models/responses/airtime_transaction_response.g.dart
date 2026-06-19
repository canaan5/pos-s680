// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'airtime_transaction_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AirtimeTransactionResponse _$AirtimeTransactionResponseFromJson(
        Map<String, dynamic> json) =>
    AirtimeTransactionResponse(
      id: json['id'] as String,
      userId: json['userId'] as String,
      accountId: json['accountId'] as String?,
      serviceType: json['serviceType'] as String,
      provider: json['provider'] as String,
      amount: (json['amount'] as num).toDouble(),
      recipient:
          AirtimeTransactionResponse._recipientFromJson(json['recipient']),
      productKey: json['productKey'] as String?,
      requestId: json['requestId'] as String?,
      customerReference: json['customerReference'] as String,
      status: json['status'] as String,
      message: json['message'] as String?,
      metadata: json['metadata'] as Map<String, dynamic>?,
      createdAt: json['createdAt'] as String,
      updatedAt: json['updatedAt'] as String?,
    );

Map<String, dynamic> _$AirtimeTransactionResponseToJson(
        AirtimeTransactionResponse instance) =>
    <String, dynamic>{
      'id': instance.id,
      'userId': instance.userId,
      'accountId': instance.accountId,
      'serviceType': instance.serviceType,
      'provider': instance.provider,
      'amount': instance.amount,
      'recipient': instance.recipient,
      'productKey': instance.productKey,
      'requestId': instance.requestId,
      'customerReference': instance.customerReference,
      'status': instance.status,
      'message': instance.message,
      'metadata': instance.metadata,
      'createdAt': instance.createdAt,
      'updatedAt': instance.updatedAt,
    };
