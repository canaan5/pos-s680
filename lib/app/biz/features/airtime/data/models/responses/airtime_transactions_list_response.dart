import 'package:json_annotation/json_annotation.dart';
import 'airtime_transaction_response.dart';

part 'airtime_transactions_list_response.g.dart';

/// API response structure for recent transactions list
/// Backend returns: {"transactions": [{...}]}
@JsonSerializable()
class AirtimeTransactionsListResponse {
  final List<AirtimeTransactionResponse> transactions;

  AirtimeTransactionsListResponse({required this.transactions});

  factory AirtimeTransactionsListResponse.fromJson(Map<String, dynamic> json) =>
      _$AirtimeTransactionsListResponseFromJson(json);

  Map<String, dynamic> toJson() =>
      _$AirtimeTransactionsListResponseToJson(this);
}
