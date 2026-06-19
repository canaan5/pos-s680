// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'electricity_purchase_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ElectricityPurchaseResponse _$ElectricityPurchaseResponseFromJson(
        Map<String, dynamic> json) =>
    ElectricityPurchaseResponse(
      id: json['id'] as String?,
      customerReference: json['customerReference'] as String?,
      bankReference: json['bankReference'] as String?,
      status: json['status'] as String?,
      message: json['message'] as String?,
      provider: json['assetProvider'] as String?,
      amount: ElectricityPurchaseResponse._parseDouble(json['amount']),
      meterNumber: json['meterNumber'] as String?,
      token: json['token'] as String?,
      units: json['units'] as String?,
      address: json['address'] as String?,
      createdAt: json['purchaseDate'] as String?,
      timeline: json['timeline'] as List<dynamic>?,
    );

Map<String, dynamic> _$ElectricityPurchaseResponseToJson(
        ElectricityPurchaseResponse instance) =>
    <String, dynamic>{
      'id': instance.id,
      'customerReference': instance.customerReference,
      'bankReference': instance.bankReference,
      'status': instance.status,
      'message': instance.message,
      'assetProvider': instance.provider,
      'amount': instance.amount,
      'meterNumber': instance.meterNumber,
      'token': instance.token,
      'units': instance.units,
      'address': instance.address,
      'purchaseDate': instance.createdAt,
      'timeline': instance.timeline,
    };
