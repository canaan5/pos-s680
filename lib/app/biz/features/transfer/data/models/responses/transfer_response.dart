import 'package:json_annotation/json_annotation.dart';

part 'transfer_response.g.dart';

@JsonSerializable()
class TransferResponse {
  @JsonKey(name: 'transaction_reference')
  final String transactionReference;

  final String status;
  final double amount;
  final double fee;

  @JsonKey(name: 'recipient_name')
  final String recipientName;

  @JsonKey(name: 'recipient_account')
  final String recipientAccount;

  @JsonKey(name: 'created_at')
  final String createdAt;

  const TransferResponse({
    required this.transactionReference,
    required this.status,
    required this.amount,
    required this.fee,
    required this.recipientName,
    required this.recipientAccount,
    required this.createdAt,
  });

  factory TransferResponse.fromJson(Map<String, dynamic> json) =>
      _$TransferResponseFromJson(json);

  Map<String, dynamic> toJson() => _$TransferResponseToJson(this);
}
