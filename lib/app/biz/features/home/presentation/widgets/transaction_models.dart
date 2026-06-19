import 'package:kashpay_pos/app/biz/features/home/data/models/responses/dashboard_response.dart';

enum TransactionType {
  moneyReceived,
  moneySent,
  dataPurchase,
  airtimeTopup,
  cableTvSubscription,
  utilityBill,
  loanReceived,
  loanRepayment,
  bettingFund,
  cashback,
  emtl,
  rewardRedemption,
  savingsDeposit,
  savingsWithdrawal,
  // POS-only: a card cashout (customer taps a card, the agent fronts the cash).
  // Debits the terminal float, so it renders as an outgoing row like moneySent
  // but with its own "Cashout" title + card badge.
  cashout,
}

class Transaction {
  final String id;
  final TransactionType type;
  final String title;
  final String subtitle;
  final double amount;
  final DateTime date;
  final String? iconUrl; // For potential dynamic icons
  final String? iconPath;

  /// The service / provider name used to look up a logo at render time.
  /// - Transfers: bank name (e.g. "GTBank", "Access Bank")
  /// - Airtime/Data: network name (e.g. "MTN", "GLO")
  /// - Cable TV: provider name (e.g. "DSTV", "GOTV")
  final String? serviceName;
  final TransactionData?
  rawData; // Optional so we don't break mock data initially

  Transaction({
    required this.id,
    required this.type,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.date,
    this.iconUrl,
    this.iconPath, // For local asset icons
    this.serviceName,
    this.rawData,
  });

  bool get isCredit =>
      type == TransactionType.moneyReceived ||
      type == TransactionType.cashback ||
      type == TransactionType.rewardRedemption ||
      type == TransactionType.savingsWithdrawal ||
      type == TransactionType.loanReceived;
}

class TransactionGroup {
  final String dateLabel;
  final List<Transaction> transactions;

  TransactionGroup({required this.dateLabel, required this.transactions});
}
