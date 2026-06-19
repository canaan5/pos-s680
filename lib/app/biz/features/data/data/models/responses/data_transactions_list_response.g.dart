// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'data_transactions_list_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DataTransactionsListResponse _$DataTransactionsListResponseFromJson(
        Map<String, dynamic> json) =>
    DataTransactionsListResponse(
      transactions: (json['transactions'] as List<dynamic>)
          .map((e) => DataPurchaseResponse.fromJson(e as Map<String, dynamic>))
          .toList(),
      total: (json['total'] as num?)?.toInt(),
      page: (json['page'] as num?)?.toInt(),
      limit: (json['limit'] as num?)?.toInt(),
    );

Map<String, dynamic> _$DataTransactionsListResponseToJson(
        DataTransactionsListResponse instance) =>
    <String, dynamic>{
      'transactions': instance.transactions,
      'total': instance.total,
      'page': instance.page,
      'limit': instance.limit,
    };
