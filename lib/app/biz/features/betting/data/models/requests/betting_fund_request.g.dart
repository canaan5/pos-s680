// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'betting_fund_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BettingFundRequest _$BettingFundRequestFromJson(Map<String, dynamic> json) =>
    BettingFundRequest(
      customerId: json['customerId'] as String,
      provider: json['provider'] as String,
      amount: (json['amount'] as num).toDouble(),
      transactionPin: json['transaction_pin'] as String,
      customerReference: json['customerReference'] as String?,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
    );

Map<String, dynamic> _$BettingFundRequestToJson(BettingFundRequest instance) =>
    <String, dynamic>{
      'customerId': instance.customerId,
      'provider': instance.provider,
      'amount': instance.amount,
      'customerReference': instance.customerReference,
      'latitude': instance.latitude,
      'longitude': instance.longitude,
      'transaction_pin': instance.transactionPin,
    };
