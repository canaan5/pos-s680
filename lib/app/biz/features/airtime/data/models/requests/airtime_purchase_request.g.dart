// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'airtime_purchase_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AirtimePurchaseRequest _$AirtimePurchaseRequestFromJson(
        Map<String, dynamic> json) =>
    AirtimePurchaseRequest(
      phoneNumber: json['phoneNumber'] as String,
      networkProvider: json['networkProvider'] as String,
      amount: (json['amount'] as num).toDouble(),
      transactionPin: json['transaction_pin'] as String,
      customerReference: json['customerReference'] as String?,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
    );

Map<String, dynamic> _$AirtimePurchaseRequestToJson(
        AirtimePurchaseRequest instance) =>
    <String, dynamic>{
      'phoneNumber': instance.phoneNumber,
      'networkProvider': instance.networkProvider,
      'amount': instance.amount,
      'customerReference': instance.customerReference,
      'latitude': instance.latitude,
      'longitude': instance.longitude,
      'transaction_pin': instance.transactionPin,
    };
