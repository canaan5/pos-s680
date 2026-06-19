// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'data_purchase_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DataPurchaseRequest _$DataPurchaseRequestFromJson(Map<String, dynamic> json) =>
    DataPurchaseRequest(
      phoneNumber: json['phoneNumber'] as String,
      networkProvider: json['networkProvider'] as String,
      tariffId: json['tariffId'] as String,
      amount: (json['amount'] as num).toDouble(),
      transactionPin: json['transaction_pin'] as String,
      customerReference: json['customerReference'] as String?,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
    );

Map<String, dynamic> _$DataPurchaseRequestToJson(
        DataPurchaseRequest instance) =>
    <String, dynamic>{
      'phoneNumber': instance.phoneNumber,
      'networkProvider': instance.networkProvider,
      'tariffId': instance.tariffId,
      'amount': instance.amount,
      'customerReference': instance.customerReference,
      'latitude': instance.latitude,
      'longitude': instance.longitude,
      'transaction_pin': instance.transactionPin,
    };
