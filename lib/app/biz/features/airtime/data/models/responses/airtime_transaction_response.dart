import 'package:json_annotation/json_annotation.dart';

part 'airtime_transaction_response.g.dart';

@JsonSerializable()
class AirtimeTransactionResponse {
  final String id;
  final String userId;
  final String? accountId;
  final String serviceType;
  final String provider;
  final double amount;

  @JsonKey(fromJson: _recipientFromJson)
  final String recipient;

  final String? productKey;
  final String? requestId;
  final String customerReference;
  final String status;
  final String? message;
  final Map<String, dynamic>? metadata;
  final String createdAt;
  final String? updatedAt;

  AirtimeTransactionResponse({
    required this.id,
    required this.userId,
    this.accountId,
    required this.serviceType,
    required this.provider,
    required this.amount,
    required this.recipient,
    this.productKey,
    this.requestId,
    required this.customerReference,
    required this.status,
    this.message,
    this.metadata,
    required this.createdAt,
    this.updatedAt,
  });

  static String _recipientFromJson(dynamic value) {
    // Handle both String and numeric recipient from API
    if (value is String) return value;
    if (value is int) return value.toString();
    if (value is num) return value.toString();
    return value.toString();
  }

  factory AirtimeTransactionResponse.fromJson(Map<String, dynamic> json) =>
      _$AirtimeTransactionResponseFromJson(json);

  Map<String, dynamic> toJson() => _$AirtimeTransactionResponseToJson(this);
}
