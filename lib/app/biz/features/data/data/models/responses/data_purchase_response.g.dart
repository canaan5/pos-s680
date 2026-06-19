// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'data_purchase_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DataPurchaseResponse _$DataPurchaseResponseFromJson(
        Map<String, dynamic> json) =>
    DataPurchaseResponse(
      id: json['id'] as String?,
      customerReference: json['customerReference'] as String?,
      bankReference: json['bankReference'] as String?,
      status: json['status'] as String?,
      message: json['message'] as String?,
      provider: json['provider'] as String?,
      planName: json['planName'] as String?,
      amount: (json['amount'] as num?)?.toDouble(),
      recipient: json['recipient'] as String?,
      createdAt: json['createdAt'] as String?,
      timeline: (json['timeline'] as List<dynamic>?)
          ?.map((e) => e as Map<String, dynamic>)
          .toList(),
    );

Map<String, dynamic> _$DataPurchaseResponseToJson(
        DataPurchaseResponse instance) =>
    <String, dynamic>{
      'id': instance.id,
      'customerReference': instance.customerReference,
      'bankReference': instance.bankReference,
      'status': instance.status,
      'message': instance.message,
      'provider': instance.provider,
      'planName': instance.planName,
      'amount': instance.amount,
      'recipient': instance.recipient,
      'createdAt': instance.createdAt,
      'timeline': instance.timeline,
    };
