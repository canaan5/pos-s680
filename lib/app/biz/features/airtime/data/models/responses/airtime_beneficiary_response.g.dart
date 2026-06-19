// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'airtime_beneficiary_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AirtimeBeneficiaryResponse _$AirtimeBeneficiaryResponseFromJson(
        Map<String, dynamic> json) =>
    AirtimeBeneficiaryResponse(
      id: json['id'] as String,
      userId: json['userId'] as String,
      serviceType: json['serviceType'] as String,
      recipient: json['recipient'] as String,
      provider: json['provider'] as String,
      nickname: json['nickname'] as String?,
      metadata: json['metadata'] as Map<String, dynamic>?,
      createdAt: json['createdAt'] as String,
      updatedAt: json['updatedAt'] as String,
    );

Map<String, dynamic> _$AirtimeBeneficiaryResponseToJson(
        AirtimeBeneficiaryResponse instance) =>
    <String, dynamic>{
      'id': instance.id,
      'userId': instance.userId,
      'serviceType': instance.serviceType,
      'recipient': instance.recipient,
      'provider': instance.provider,
      'nickname': instance.nickname,
      'metadata': instance.metadata,
      'createdAt': instance.createdAt,
      'updatedAt': instance.updatedAt,
    };
