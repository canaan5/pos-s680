// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tv_beneficiary_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TVBeneficiaryResponse _$TVBeneficiaryResponseFromJson(
        Map<String, dynamic> json) =>
    TVBeneficiaryResponse(
      id: json['id'] as String,
      serviceType: json['service_type'] as String,
      recipient: json['recipient'] as String,
      provider: json['provider'] as String,
      nickname: json['nickname'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _$TVBeneficiaryResponseToJson(
        TVBeneficiaryResponse instance) =>
    <String, dynamic>{
      'id': instance.id,
      'service_type': instance.serviceType,
      'recipient': instance.recipient,
      'provider': instance.provider,
      'nickname': instance.nickname,
      'createdAt': instance.createdAt.toIso8601String(),
    };
