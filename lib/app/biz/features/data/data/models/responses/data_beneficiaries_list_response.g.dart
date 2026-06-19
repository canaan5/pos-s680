// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'data_beneficiaries_list_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DataBeneficiariesListResponse _$DataBeneficiariesListResponseFromJson(
        Map<String, dynamic> json) =>
    DataBeneficiariesListResponse(
      beneficiaries: (json['beneficiaries'] as List<dynamic>)
          .map((e) =>
              DataBeneficiaryResponse.fromJson(e as Map<String, dynamic>))
          .toList(),
      total: (json['total'] as num?)?.toInt(),
      page: (json['page'] as num?)?.toInt(),
      limit: (json['limit'] as num?)?.toInt(),
    );

Map<String, dynamic> _$DataBeneficiariesListResponseToJson(
        DataBeneficiariesListResponse instance) =>
    <String, dynamic>{
      'beneficiaries': instance.beneficiaries,
      'total': instance.total,
      'page': instance.page,
      'limit': instance.limit,
    };
