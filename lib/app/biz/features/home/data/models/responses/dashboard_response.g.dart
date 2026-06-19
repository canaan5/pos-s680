// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dashboard_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DashboardResponse _$DashboardResponseFromJson(Map<String, dynamic> json) =>
    DashboardResponse(
      user: json['user'] == null
          ? null
          : UserProfileResponse.fromJson(json['user'] as Map<String, dynamic>),
      account: json['account'] == null
          ? null
          : AccountResponse.fromJson(json['account'] as Map<String, dynamic>),
      recentTransactions: (json['recent_transactions'] as List<dynamic>)
          .map((e) => TransactionData.fromJson(e as Map<String, dynamic>))
          .toList(),
      stats: QuickStats.fromJson(json['stats'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$DashboardResponseToJson(DashboardResponse instance) =>
    <String, dynamic>{
      'user': instance.user,
      'account': instance.account,
      'recent_transactions': instance.recentTransactions,
      'stats': instance.stats,
    };

TransactionData _$TransactionDataFromJson(Map<String, dynamic> json) =>
    TransactionData(
      id: json['id'] as String,
      reference: json['reference'] as String?,
      type: json['type'] as String,
      category: json['category'] as String?,
      amount: json['amount'] as String,
      fee: json['fee'] as String?,
      currency: json['currency'] as String,
      description: json['description'] as String,
      status: json['status'] as String,
      balanceBefore: json['balance_before'] as String?,
      balanceAfter: json['balance_after'] as String?,
      recipientName: json['recipient_name'] as String?,
      senderName: json['sender_name'] as String?,
      senderAccount: json['sender_account'] as String?,
      senderBankCode: json['sender_bank_code'] as String?,
      senderBankName: json['sender_bank_name'] as String?,
      recipientBankCode: json['recipient_bank_code'] as String?,
      recipientBankName: json['recipient_bank_name'] as String?,
      recipientAccount: json['recipient_account'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      timeline: (json['timeline'] as List<dynamic>?)
          ?.map((e) => e as Map<String, dynamic>)
          .toList(),
      metadata: json['metadata'] as Map<String, dynamic>?,
    );

Map<String, dynamic> _$TransactionDataToJson(TransactionData instance) =>
    <String, dynamic>{
      'id': instance.id,
      'reference': instance.reference,
      'type': instance.type,
      'category': instance.category,
      'amount': instance.amount,
      'fee': instance.fee,
      'currency': instance.currency,
      'description': instance.description,
      'status': instance.status,
      'balance_before': instance.balanceBefore,
      'balance_after': instance.balanceAfter,
      'recipient_name': instance.recipientName,
      'sender_name': instance.senderName,
      'sender_account': instance.senderAccount,
      'sender_bank_code': instance.senderBankCode,
      'sender_bank_name': instance.senderBankName,
      'recipient_bank_code': instance.recipientBankCode,
      'recipient_bank_name': instance.recipientBankName,
      'recipient_account': instance.recipientAccount,
      'created_at': instance.createdAt.toIso8601String(),
      'timeline': instance.timeline,
      'metadata': instance.metadata,
    };

QuickStats _$QuickStatsFromJson(Map<String, dynamic> json) => QuickStats(
      totalBalance: json['total_balance'] as String,
      pendingCount: (json['pending_transactions_count'] as num).toInt(),
      completedToday: (json['completed_today_count'] as num).toInt(),
    );

Map<String, dynamic> _$QuickStatsToJson(QuickStats instance) =>
    <String, dynamic>{
      'total_balance': instance.totalBalance,
      'pending_transactions_count': instance.pendingCount,
      'completed_today_count': instance.completedToday,
    };
