// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tv_beneficiaries_list_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TVBeneficiariesListResponse _$TVBeneficiariesListResponseFromJson(
        Map<String, dynamic> json) =>
    TVBeneficiariesListResponse(
      status: json['status'] as String,
      message: json['message'] as String,
      beneficiaries: (json['data'] as List<dynamic>?)
              ?.map((e) =>
                  TVBeneficiaryResponse.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$TVBeneficiariesListResponseToJson(
        TVBeneficiariesListResponse instance) =>
    <String, dynamic>{
      'status': instance.status,
      'message': instance.message,
      'data': instance.beneficiaries,
    };
