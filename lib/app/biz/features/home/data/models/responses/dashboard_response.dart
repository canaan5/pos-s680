import 'package:json_annotation/json_annotation.dart';
import 'package:kashpay_pos/app/biz/features/home/data/models/responses/user_profile_response.dart';
import 'package:kashpay_pos/app/biz/features/home/data/models/responses/account_response.dart';

part 'dashboard_response.g.dart';

@JsonSerializable()
class DashboardResponse {
  @JsonKey(name: 'user')
  final UserProfileResponse? user;

  @JsonKey(name: 'account')
  final AccountResponse? account;

  @JsonKey(name: 'recent_transactions')
  final List<TransactionData> recentTransactions;

  @JsonKey(name: 'stats')
  final QuickStats stats;

  DashboardResponse({
    this.user,
    this.account,
    required this.recentTransactions,
    required this.stats,
  });

  factory DashboardResponse.fromJson(Map<String, dynamic> json) =>
      _$DashboardResponseFromJson(json);

  Map<String, dynamic> toJson() => _$DashboardResponseToJson(this);
}

@JsonSerializable()
class TransactionData {
  @JsonKey(name: 'id')
  final String id;

  @JsonKey(name: 'reference')
  final String? reference;

  @JsonKey(name: 'type')
  final String type;

  @JsonKey(name: 'category')
  final String? category;

  @JsonKey(name: 'amount')
  final String amount;

  @JsonKey(name: 'fee')
  final String? fee;

  @JsonKey(name: 'currency')
  final String currency;

  @JsonKey(name: 'description')
  final String description;

  @JsonKey(name: 'status')
  final String status;

  @JsonKey(name: 'balance_before')
  final String? balanceBefore;

  @JsonKey(name: 'balance_after')
  final String? balanceAfter;

  @JsonKey(name: 'recipient_name')
  final String? recipientName;

  @JsonKey(name: 'sender_name')
  final String? senderName;

  @JsonKey(name: 'sender_account')
  final String? senderAccount;

  /// Only present on INWARD_TRANSFER transactions
  @JsonKey(name: 'sender_bank_code')
  final String? senderBankCode;

  /// Only present on INWARD_TRANSFER transactions
  @JsonKey(name: 'sender_bank_name')
  final String? senderBankName;

  /// Only present on OUTWARD_TRANSFER transactions
  @JsonKey(name: 'recipient_bank_code')
  final String? recipientBankCode;

  /// Only present on OUTWARD_TRANSFER transactions
  @JsonKey(name: 'recipient_bank_name')
  final String? recipientBankName;

  @JsonKey(name: 'recipient_account')
  final String? recipientAccount;

  @JsonKey(name: 'created_at')
  final DateTime createdAt;

  @JsonKey(name: 'timeline')
  final List<Map<String, dynamic>>? timeline;

  @JsonKey(name: 'metadata')
  final Map<String, dynamic>? metadata;

  TransactionData({
    required this.id,
    this.reference,
    required this.type,
    this.category,
    required this.amount,
    this.fee,
    required this.currency,
    required this.description,
    required this.status,
    this.balanceBefore,
    this.balanceAfter,
    this.recipientName,
    this.senderName,
    this.senderAccount,
    this.senderBankCode,
    this.senderBankName,
    this.recipientBankCode,
    this.recipientBankName,
    this.recipientAccount,
    required this.createdAt,
    this.timeline,
    this.metadata,
  });

  factory TransactionData.fromJson(Map<String, dynamic> json) {
    // Fallback parsing for paginated /transactions endpoint which returns raw ent.Transaction
    if (json.containsKey('metadata') && json['metadata'] != null) {
      final meta = json['metadata'] as Map<String, dynamic>;
      // Inward transfer bank info
      if (!json.containsKey('sender_bank_code') &&
          meta.containsKey('originator_bank_code')) {
        json['sender_bank_code'] = meta['originator_bank_code'];
      }
      if (!json.containsKey('sender_bank_name') &&
          meta.containsKey('originator_bank_name')) {
        json['sender_bank_name'] = meta['originator_bank_name'];
      }
      // Outward transfer bank info
      if (!json.containsKey('recipient_bank_code') &&
          meta.containsKey('recipient_bank_code')) {
        json['recipient_bank_code'] = meta['recipient_bank_code'];
      }
      if (!json.containsKey('recipient_bank_name') &&
          meta.containsKey('recipient_bank_name')) {
        json['recipient_bank_name'] = meta['recipient_bank_name'];
      }
      if (!json.containsKey('sender_name') &&
          json.containsKey('counterparty_name')) {
        json['sender_name'] = json['counterparty_name'];
        json['recipient_name'] = json['counterparty_name'];
      }
      if (!json.containsKey('sender_account') &&
          json.containsKey('counterparty_account')) {
        json['sender_account'] = json['counterparty_account'];
        json['recipient_account'] = json['counterparty_account'];
      }
    }

    return _$TransactionDataFromJson(json);
  }

  Map<String, dynamic> toJson() => _$TransactionDataToJson(this);
}

@JsonSerializable()
class QuickStats {
  @JsonKey(name: 'total_balance')
  final String totalBalance;

  @JsonKey(name: 'pending_transactions_count')
  final int pendingCount;

  @JsonKey(name: 'completed_today_count')
  final int completedToday;

  QuickStats({
    required this.totalBalance,
    required this.pendingCount,
    required this.completedToday,
  });

  factory QuickStats.fromJson(Map<String, dynamic> json) =>
      _$QuickStatsFromJson(json);

  Map<String, dynamic> toJson() => _$QuickStatsToJson(this);
}
