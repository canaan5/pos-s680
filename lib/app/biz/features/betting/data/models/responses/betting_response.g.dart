// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'betting_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BettingResponse _$BettingResponseFromJson(Map<String, dynamic> json) =>
    BettingResponse(
      amountPaid: json['amountPaid'] as num?,
      customerReference: json['customerReference'] as String?,
      bankReference: json['bankReference'] as String?,
      status: json['status'] as String?,
      paidAt: json['paidAt'] as String?,
      isSuccessful: json['isSuccessful'] as String?,
      id: json['id'] as String?,
      timeline: (json['timeline'] as List<dynamic>?)
          ?.map((e) => e as Map<String, dynamic>)
          .toList(),
    );

Map<String, dynamic> _$BettingResponseToJson(BettingResponse instance) =>
    <String, dynamic>{
      'amountPaid': instance.amountPaid,
      'customerReference': instance.customerReference,
      'bankReference': instance.bankReference,
      'status': instance.status,
      'paidAt': instance.paidAt,
      'isSuccessful': instance.isSuccessful,
      'id': instance.id,
      'timeline': instance.timeline,
    };
