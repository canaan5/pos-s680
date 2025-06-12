// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'activity.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$ActivityModelImpl _$$ActivityModelImplFromJson(Map<String, dynamic> json) =>
    _$ActivityModelImpl(
      id: (json['id'] as num?)?.toInt(),
      loading: json['loading'] as bool? ?? true,
      balance: (json['balance'] as num?)?.toDouble() ?? 0,
      credit: (json['credit'] as num?)?.toDouble() ?? 0,
      debit: (json['debit'] as num?)?.toDouble() ?? 0,
      chart: json['chart'] as Map<String, dynamic>? ?? const {},
      transactions: (json['transactions'] as List<dynamic>?)
              ?.map((e) =>
                  WalletTransactionModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      filter: json['filter'] as String? ?? 'This Month',
    );

Map<String, dynamic> _$$ActivityModelImplToJson(_$ActivityModelImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'loading': instance.loading,
      'balance': instance.balance,
      'credit': instance.credit,
      'debit': instance.debit,
      'chart': instance.chart,
      'transactions': instance.transactions,
      'filter': instance.filter,
    };
