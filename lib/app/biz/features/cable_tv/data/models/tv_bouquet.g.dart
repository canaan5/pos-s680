// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tv_bouquet.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TVBouquet _$TVBouquetFromJson(Map<String, dynamic> json) => TVBouquet(
      code: json['productKey'] as String,
      name: json['name'] as String,
      amount: _doubleFromDynamic(json['amount']),
      currency: json['currency'] as String?,
    );

Map<String, dynamic> _$TVBouquetToJson(TVBouquet instance) => <String, dynamic>{
      'productKey': instance.code,
      'name': instance.name,
      'amount': instance.amount,
      'currency': instance.currency,
    };
