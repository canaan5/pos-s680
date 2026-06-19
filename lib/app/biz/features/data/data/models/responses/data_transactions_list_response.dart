import 'package:json_annotation/json_annotation.dart';
import 'data_purchase_response.dart';

part 'data_transactions_list_response.g.dart';

@JsonSerializable()
class DataTransactionsListResponse {
  final List<DataPurchaseResponse> transactions;
  final int? total;
  final int? page;
  final int? limit;

  DataTransactionsListResponse({
    required this.transactions,
    this.total,
    this.page,
    this.limit,
  });

  factory DataTransactionsListResponse.fromJson(Map<String, dynamic> json) =>
      _$DataTransactionsListResponseFromJson(json);

  Map<String, dynamic> toJson() => _$DataTransactionsListResponseToJson(this);
}
