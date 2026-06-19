// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'add_beneficiary_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AddBeneficiaryRequest _$AddBeneficiaryRequestFromJson(
        Map<String, dynamic> json) =>
    AddBeneficiaryRequest(
      serviceType: json['serviceType'] as String,
      recipient: json['recipient'] as String,
      provider: json['provider'] as String,
      nickname: json['nickname'] as String?,
    );

Map<String, dynamic> _$AddBeneficiaryRequestToJson(
        AddBeneficiaryRequest instance) =>
    <String, dynamic>{
      'serviceType': instance.serviceType,
      'recipient': instance.recipient,
      'provider': instance.provider,
      'nickname': instance.nickname,
    };
