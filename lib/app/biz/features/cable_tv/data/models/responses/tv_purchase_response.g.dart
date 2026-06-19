// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tv_purchase_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TVPurchaseResponse _$TVPurchaseResponseFromJson(Map<String, dynamic> json) =>
    TVPurchaseResponse(
      id: json['id'] as String?,
      customerReference: json['customerReference'] as String?,
      bankReference: json['bankReference'] as String?,
      status: json['status'] as String?,
      message: json['message'] as String?,
      provider: json['provider'] as String?,
      bouquetName: json['bouquetName'] as String?,
      amount: (json['amount'] as num?)?.toDouble(),
      smartCardNumber: json['smartCardNumber'] as String?,
      recipient: json['recipient'] as String?,
      createdAt: json['createdAt'] as String?,
      timeline: (json['timeline'] as List<dynamic>?)
          ?.map((e) => e as Map<String, dynamic>)
          .toList(),
    );

Map<String, dynamic> _$TVPurchaseResponseToJson(TVPurchaseResponse instance) =>
    <String, dynamic>{
      'id': instance.id,
      'customerReference': instance.customerReference,
      'bankReference': instance.bankReference,
      'status': instance.status,
      'message': instance.message,
      'provider': instance.provider,
      'bouquetName': instance.bouquetName,
      'amount': instance.amount,
      'smartCardNumber': instance.smartCardNumber,
      'recipient': instance.recipient,
      'createdAt': instance.createdAt,
      'timeline': instance.timeline,
    };
