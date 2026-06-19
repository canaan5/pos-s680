// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tv_transactions_list_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TVTransactionsListResponse _$TVTransactionsListResponseFromJson(
        Map<String, dynamic> json) =>
    TVTransactionsListResponse(
      status: json['status'] as String,
      message: json['message'] as String,
      transactions: (json['data'] as List<dynamic>?)
              ?.map(
                  (e) => TVPurchaseResponse.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$TVTransactionsListResponseToJson(
        TVTransactionsListResponse instance) =>
    <String, dynamic>{
      'status': instance.status,
      'message': instance.message,
      'data': instance.transactions,
    };
