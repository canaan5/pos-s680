// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'airtime_beneficiaries_list_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AirtimeBeneficiariesListResponse _$AirtimeBeneficiariesListResponseFromJson(
        Map<String, dynamic> json) =>
    AirtimeBeneficiariesListResponse(
      beneficiaries: (json['beneficiaries'] as List<dynamic>)
          .map((e) =>
              AirtimeBeneficiaryResponse.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$AirtimeBeneficiariesListResponseToJson(
        AirtimeBeneficiariesListResponse instance) =>
    <String, dynamic>{
      'beneficiaries': instance.beneficiaries,
    };
