// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payment.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$PaymentModelImpl _$$PaymentModelImplFromJson(Map<String, dynamic> json) =>
    _$PaymentModelImpl(
      service: json['service'] as String? ?? '',
      serviceId: json['serviceId'] as String? ?? '',
      provider: json['provider'] as String? ?? '',
      providerLogo: json['providerLogo'] as String? ?? '',
      recipient: json['recipient'] as String? ?? '',
      type: json['type'] as String? ?? 'PREPAID',
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      fees: (json['fees'] as List<dynamic>?)
              ?.map((e) => FeeModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      fee: json['fee'] as num? ?? 0,
      code: json['code'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      name: json['name'] as String? ?? '',
      accountNumber: json['accountNumber'] as String? ?? '',
      accountName: json['accountName'] as String? ?? '',
      bank: json['bank'] as String? ?? '',
      bankCode: json['bankCode'] as String? ?? '',
      address: json['address'] as String? ?? '',
      narration: json['narration'] as String? ?? '',
      latitude: json['latitude'] as String? ?? '',
      longitude: json['longitude'] as String? ?? '',
      paymentData: json['paymentData'] ?? null,
      saveBeneficiary: json['saveBeneficiary'] as bool? ?? false,
      package: json['package'] as Map<String, dynamic>? ?? const {},
    );

Map<String, dynamic> _$$PaymentModelImplToJson(_$PaymentModelImpl instance) =>
    <String, dynamic>{
      'service': instance.service,
      'serviceId': instance.serviceId,
      'provider': instance.provider,
      'providerLogo': instance.providerLogo,
      'recipient': instance.recipient,
      'type': instance.type,
      'amount': instance.amount,
      'fees': instance.fees,
      'fee': instance.fee,
      'code': instance.code,
      'phone': instance.phone,
      'name': instance.name,
      'accountNumber': instance.accountNumber,
      'accountName': instance.accountName,
      'bank': instance.bank,
      'bankCode': instance.bankCode,
      'address': instance.address,
      'narration': instance.narration,
      'latitude': instance.latitude,
      'longitude': instance.longitude,
      'paymentData': instance.paymentData,
      'saveBeneficiary': instance.saveBeneficiary,
      'package': instance.package,
    };
