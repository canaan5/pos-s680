// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tv_purchase_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TVPurchaseRequest _$TVPurchaseRequestFromJson(Map<String, dynamic> json) =>
    TVPurchaseRequest(
      smartCardNumber: json['smartCardNumber'] as String,
      provider: json['provider'] as String,
      bouquetProductKey: json['bouquetProductKey'] as String,
      requestId: json['requestId'] as String,
      customerReference: json['customerReference'] as String,
      transactionPin: json['transaction_pin'] as String,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
    );

Map<String, dynamic> _$TVPurchaseRequestToJson(TVPurchaseRequest instance) =>
    <String, dynamic>{
      'smartCardNumber': instance.smartCardNumber,
      'provider': instance.provider,
      'bouquetProductKey': instance.bouquetProductKey,
      'requestId': instance.requestId,
      'customerReference': instance.customerReference,
      'latitude': instance.latitude,
      'longitude': instance.longitude,
      'transaction_pin': instance.transactionPin,
    };
