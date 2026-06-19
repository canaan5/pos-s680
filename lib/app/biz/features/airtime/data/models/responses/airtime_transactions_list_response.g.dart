// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'airtime_transactions_list_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AirtimeTransactionsListResponse _$AirtimeTransactionsListResponseFromJson(
        Map<String, dynamic> json) =>
    AirtimeTransactionsListResponse(
      transactions: (json['transactions'] as List<dynamic>)
          .map((e) =>
              AirtimeTransactionResponse.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$AirtimeTransactionsListResponseToJson(
        AirtimeTransactionsListResponse instance) =>
    <String, dynamic>{
      'transactions': instance.transactions,
    };
