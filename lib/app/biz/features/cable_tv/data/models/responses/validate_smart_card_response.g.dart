// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'validate_smart_card_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ValidateSmartCardResponse _$ValidateSmartCardResponseFromJson(
        Map<String, dynamic> json) =>
    ValidateSmartCardResponse(
      customerName: json['accountName'] as String,
      smartCardNumber: json['smartCardNumber'] as String,
      currentPackage: json['currentBouquet'] == null
          ? null
          : CurrentPackage.fromJson(
              json['currentBouquet'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$ValidateSmartCardResponseToJson(
        ValidateSmartCardResponse instance) =>
    <String, dynamic>{
      'accountName': instance.customerName,
      'smartCardNumber': instance.smartCardNumber,
      'currentBouquet': instance.currentPackage,
    };

CurrentPackage _$CurrentPackageFromJson(Map<String, dynamic> json) =>
    CurrentPackage(
      code: json['code'] as String,
      name: json['name'] as String,
    );

Map<String, dynamic> _$CurrentPackageToJson(CurrentPackage instance) =>
    <String, dynamic>{
      'code': instance.code,
      'name': instance.name,
    };
