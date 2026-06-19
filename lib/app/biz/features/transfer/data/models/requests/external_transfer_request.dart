import 'package:json_annotation/json_annotation.dart';

part 'external_transfer_request.g.dart';

@JsonSerializable()
class ExternalTransferRequest {
  @JsonKey(name: 'source_account_id')
  final String sourceAccountId;

  @JsonKey(name: 'destination_account_number')
  final String destinationAccountNumber;

  @JsonKey(name: 'destination_bank_code')
  final String destinationBankCode;

  @JsonKey(name: 'destination_account_name')
  final String destinationAccountName;

  @JsonKey(name: 'name_enquiry_ref')
  final String nameEnquiryRef;

  final double amount;
  final String currency;
  final String? note;

  @JsonKey(name: 'transaction_pin')
  final String transactionPin;

  const ExternalTransferRequest({
    required this.sourceAccountId,
    required this.destinationAccountNumber,
    required this.destinationBankCode,
    required this.destinationAccountName,
    required this.nameEnquiryRef,
    required this.amount,
    required this.currency,
    this.note,
    required this.transactionPin,
  });

  factory ExternalTransferRequest.fromJson(Map<String, dynamic> json) =>
      _$ExternalTransferRequestFromJson(json);

  Map<String, dynamic> toJson() => _$ExternalTransferRequestToJson(this);
}
