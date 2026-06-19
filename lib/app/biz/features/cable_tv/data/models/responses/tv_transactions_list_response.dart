import 'package:json_annotation/json_annotation.dart';
import 'tv_purchase_response.dart';

part 'tv_transactions_list_response.g.dart';

@JsonSerializable()
class TVTransactionsListResponse {
  final String status;
  final String message;

  @JsonKey(name: 'data')
  final List<TVPurchaseResponse> transactions;

  TVTransactionsListResponse({
    required this.status,
    required this.message,
    this.transactions = const [],
  });

  factory TVTransactionsListResponse.fromJson(Map<String, dynamic> json) =>
      _$TVTransactionsListResponseFromJson(json);

  Map<String, dynamic> toJson() => _$TVTransactionsListResponseToJson(this);
}
