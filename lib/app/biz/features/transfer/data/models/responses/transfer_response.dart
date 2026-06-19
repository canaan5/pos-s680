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

  /// The transfer endpoint returns the account-centric shape
  /// `{reference, account_name, account_number, amount, fee, status, …}` with
  /// `amount`/`fee` as strings (e.g. "50"). Normalise to the keys/types the
  /// generated parser expects so a successful transfer is never misreported as
  /// a failure (which would otherwise tempt the user into a double-send).
  factory TransferResponse.fromJson(Map<String, dynamic> json) =>
      _$TransferResponseFromJson({
        'transaction_reference':
            json['transaction_reference'] ?? json['reference'] ?? '',
        'status': json['status'] ?? '',
        'amount': _toNum(json['amount']),
        'fee': _toNum(json['fee']),
        'recipient_name':
            json['recipient_name'] ?? json['account_name'] ?? '',
        'recipient_account':
            json['recipient_account'] ?? json['account_number'] ?? '',
        'created_at': json['created_at'] ?? '',
      });

  static num _toNum(dynamic value) {
    if (value is num) return value;
    return num.tryParse(value?.toString() ?? '') ?? 0;
  }

  Map<String, dynamic> toJson() => _$TransferResponseToJson(this);
}
