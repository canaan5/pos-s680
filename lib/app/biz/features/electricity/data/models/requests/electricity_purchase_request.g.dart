// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'electricity_purchase_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ElectricityPurchaseRequest _$ElectricityPurchaseRequestFromJson(
        Map<String, dynamic> json) =>
    ElectricityPurchaseRequest(
      meterNumber: json['meter'] as String,
      provider: json['disco'] as String,
      amount: (json['amount'] as num).toDouble(),
      meterType: json['vendType'] as String,
      transactionPin: json['transaction_pin'] as String,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
    );

Map<String, dynamic> _$ElectricityPurchaseRequestToJson(
        ElectricityPurchaseRequest instance) =>
    <String, dynamic>{
      'meter': instance.meterNumber,
      'disco': instance.provider,
      'amount': instance.amount,
      'vendType': instance.meterType,
      'latitude': instance.latitude,
      'longitude': instance.longitude,
      'transaction_pin': instance.transactionPin,
    };
