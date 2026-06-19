import 'package:json_annotation/json_annotation.dart';

part 'transfer_request.g.dart';

@JsonSerializable()
class TransferRequest {
  @JsonKey(name: 'source_account_id')
  final String sourceAccountId;

  @JsonKey(name: 'destination_account_number')
  final String destinationAccountNumber;

  @JsonKey(name: 'destination_bank_code')
  final String destinationBankCode;

  final double amount;
  final String currency;
  final String? note;

  @JsonKey(name: 'transaction_pin')
  final String transactionPin;

  const TransferRequest({
    required this.sourceAccountId,
    required this.destinationAccountNumber,
    required this.destinationBankCode,
    required this.amount,
    required this.currency,
    this.note,
    required this.transactionPin,
  });

  factory TransferRequest.fromJson(Map<String, dynamic> json) =>
      _$TransferRequestFromJson(json);

  Map<String, dynamic> toJson() => _$TransferRequestToJson(this);
}
