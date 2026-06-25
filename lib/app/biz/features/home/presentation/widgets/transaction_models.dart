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
  // Credits the agent's float — the agent is reimbursed for the cash advanced —
  // so it renders as an incoming row with its own "Cashout" title + card badge.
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
      type == TransactionType.loanReceived ||
      // A cashout reimburses the agent's float, so it is incoming money.
      type == TransactionType.cashout;
}

class TransactionGroup {
  final String dateLabel;
  final List<Transaction> transactions;

  TransactionGroup({required this.dateLabel, required this.transactions});
}

/// Normalized lifecycle state of a transaction, derived from the raw backend
/// `status` string so list rows can flag failures / pending at a glance without
/// the user having to open the receipt.
enum TxnStatus { success, pending, failed }

extension TransactionStatusX on Transaction {
  TxnStatus get status {
    final s = (rawData?.status ?? '').toLowerCase().trim();
    if (s.isEmpty) return TxnStatus.success;
    if (s.contains('fail') ||
        s.contains('revers') ||
        s.contains('declin') ||
        s.contains('timeout') ||
        s.contains('cancel') ||
        s.contains('error')) {
      return TxnStatus.failed;
    }
    if (s.contains('pend') || s.contains('process')) {
      return TxnStatus.pending;
    }
    return TxnStatus.success;
  }
}
