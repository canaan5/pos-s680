// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$UserModelImpl _$$UserModelImplFromJson(Map<String, dynamic> json) =>
    _$UserModelImpl(
      id: (json['id'] as num?)?.toInt(),
      address: json['address'] as String? ?? '',
      avatar: json['avatar'] as String? ?? '',
      businessName: json['business_name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      firstName: json['first_name'] as String? ?? '',
      otherNames: json['other_names'] as String? ?? '',
      level: json['level'] as String? ?? '',
      tid: json['tid'] as String? ?? '',
      mid: json['mid'] as String? ?? '',
      name: json['name'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      serial: json['serial'] as String? ?? '',
      terminalStatus: json['terminal_status'] as String? ?? '',
      accountNumber: json['account_number'] as String? ?? '',
      balance: (json['balance'] as num?)?.toDouble() ?? 0,
      bank: json['bank'] as String? ?? '',
      adminPin: json['admin_pin'] as String? ?? '',
      accessToken: json['access_token'] as Map<String, dynamic>? ?? const {},
      isLoggedIn: json['is_logged_in'] as bool? ?? false,
      hideBalance: json['hide_balance'] as bool? ?? false,
      transactions: (json['transactions'] as List<dynamic>?)
              ?.map((e) => TransactionModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      wallet: json['wallet'] as Map<String, dynamic>? ?? const {},
      summary: json['summary'] as Map<String, dynamic>? ?? const {},
      pinScreen: json['pin_screen'] as String? ?? 'changePin',
    );

Map<String, dynamic> _$$UserModelImplToJson(_$UserModelImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'address': instance.address,
      'avatar': instance.avatar,
      'business_name': instance.businessName,
      'email': instance.email,
      'first_name': instance.firstName,
      'other_names': instance.otherNames,
      'level': instance.level,
      'tid': instance.tid,
      'mid': instance.mid,
      'name': instance.name,
      'phone': instance.phone,
      'serial': instance.serial,
      'terminal_status': instance.terminalStatus,
      'account_number': instance.accountNumber,
      'balance': instance.balance,
      'bank': instance.bank,
      'admin_pin': instance.adminPin,
      'access_token': instance.accessToken,
      'is_logged_in': instance.isLoggedIn,
      'hide_balance': instance.hideBalance,
      'transactions': instance.transactions,
      'wallet': instance.wallet,
      'summary': instance.summary,
      'pin_screen': instance.pinScreen,
    };
