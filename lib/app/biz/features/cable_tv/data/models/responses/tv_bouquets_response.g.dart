// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tv_bouquets_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TVBouquetsResponse _$TVBouquetsResponseFromJson(Map<String, dynamic> json) =>
    TVBouquetsResponse(
      status: json['status'] as String,
      message: json['message'] as String,
      bouquets: (json['data'] as List<dynamic>?)
              ?.map((e) => TVBouquet.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$TVBouquetsResponseToJson(TVBouquetsResponse instance) =>
    <String, dynamic>{
      'status': instance.status,
      'message': instance.message,
      'data': instance.bouquets,
    };
