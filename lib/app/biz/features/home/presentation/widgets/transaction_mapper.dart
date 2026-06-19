import 'package:intl/intl.dart';

import 'package:kashpay_pos/app/biz/core/theme/icons.dart';
import 'package:kashpay_pos/app/biz/features/home/data/models/responses/dashboard_response.dart';
import 'package:kashpay_pos/app/biz/features/home/presentation/widgets/transaction_models.dart';

/// Single source of truth for turning a raw [TransactionData] from
/// `GET /business/transactions` into a display-ready [Transaction]. Shared by
/// the home recent-transactions card and the full history page, so a row looks
/// the same wherever it appears and taps through to the same details view.
///
/// The business ledger tags rows with `type` (credit|debit) and a `category`
/// such as `business_transfer`, `business_airtime`, `pos_settlement`,
/// `business_savings_deposit`, `business_loan_repayment`, `collection`. We
/// match on substrings rather than exact strings so a new `business_*` variant
/// still lands on a sensible bucket instead of the generic fallback.
class TransactionMapper {
  TransactionMapper._();

  static Transaction fromData(TransactionData data) {
    final type = _mapType(data);
    final fallbackDate =
        DateFormat('MMM d, yyyy').format(data.createdAt.toLocal());

    String title = data.description;
    String subtitle = '';
    String? iconPath;
    String? serviceName;

    switch (type) {
      case TransactionType.moneyReceived:
        title = 'Money Received';
        final bankName = data.senderBankName?.isNotEmpty == true
            ? data.senderBankName!
            : _extractBankName('${data.senderName ?? ''} ${data.description}');
        final sender = data.senderName?.isNotEmpty == true
            ? data.senderName!
            : 'Unknown';
        final bankSuffix =
            bankName != null && bankName.isNotEmpty ? ' • $bankName' : '';
        subtitle = 'FROM ${sender.toUpperCase()}$bankSuffix';
        serviceName = bankName ?? data.senderBankName;
        break;
      case TransactionType.moneySent:
        title = 'Money Sent';
        final bankName = data.recipientBankName?.isNotEmpty == true
            ? data.recipientBankName!
            : _extractBankName(
                '${data.recipientName ?? ''} ${data.description}');
        final recipient = data.recipientName?.isNotEmpty == true
            ? data.recipientName!
            : 'Unknown';
        final bankSuffix =
            bankName != null && bankName.isNotEmpty ? ' • $bankName' : '';
        subtitle = 'TO ${recipient.toUpperCase()}$bankSuffix';
        serviceName = bankName ?? data.recipientBankName;
        break;
      case TransactionType.airtimeTopup:
        title = 'Airtime Topup';
        serviceName = _providerName(data);
        subtitle = _extractPhone(data.description) ??
            data.recipientName ??
            data.recipientAccount ??
            fallbackDate;
        break;
      case TransactionType.dataPurchase:
        title = 'Data Purchase';
        serviceName = _providerName(data);
        subtitle = _extractPhone(data.description) ??
            data.recipientName ??
            data.recipientAccount ??
            fallbackDate;
        break;
      case TransactionType.cableTvSubscription:
        title = 'Cable TV Subscription';
        serviceName = _providerName(data);
        subtitle = data.recipientName != null
            ? 'IUC - ${data.recipientName}'
            : fallbackDate;
        break;
      case TransactionType.utilityBill:
        title = 'Electricity Bill';
        serviceName = _providerName(data);
        subtitle = data.recipientName ?? data.recipientAccount ?? fallbackDate;
        iconPath = serviceName == null ? AppIcons.electricity : null;
        break;
      case TransactionType.bettingFund:
        title = 'Betting';
        serviceName = _providerName(data);
        subtitle =
            data.recipientName ?? data.recipientAccount ?? fallbackDate;
        break;
      case TransactionType.cashout:
        title = 'Cashout';
        // The device feed serialises pos_cashouts with the card label
        // ("VERVE 5078******5568") in recipient_name; fall back to the
        // description so the row never collapses to an empty subtitle.
        final card = data.recipientName?.isNotEmpty == true
            ? data.recipientName!
            : (data.description.isNotEmpty ? data.description : 'Card cashout');
        subtitle = card.toUpperCase();
        serviceName = card;
        break;
      case TransactionType.loanReceived:
        title = 'Loan Disbursement';
        subtitle = 'FROM CASHBRIDGE PAY';
        serviceName = 'Cashbridge MFB';
        break;
      case TransactionType.loanRepayment:
        title = 'Loan Repayment';
        subtitle = 'TO CASHBRIDGE PAY';
        serviceName = 'Cashbridge MFB';
        break;
      case TransactionType.savingsDeposit:
        title = 'Savings Deposit';
        subtitle = 'TO BUSINESS SAVINGS';
        serviceName = 'Cashbridge Savings';
        break;
      case TransactionType.savingsWithdrawal:
        title = 'Savings Withdrawal';
        subtitle = 'FROM BUSINESS SAVINGS';
        serviceName = 'Cashbridge Savings';
        break;
      case TransactionType.cashback:
        title = 'Cashback';
        subtitle = 'FROM CASHBRIDGE PAY';
        serviceName = 'Cashbridge MFB';
        break;
      case TransactionType.emtl:
        title = 'FGN EMTL';
        subtitle = 'Electronic Money Transfer Levy';
        break;
      default:
        title = data.description.isNotEmpty ? data.description : 'Transaction';
        subtitle = fallbackDate;
    }

    return Transaction(
      id: data.id,
      type: type,
      title: title,
      subtitle: subtitle,
      amount: double.tryParse(data.amount) ?? 0.0,
      date: data.createdAt,
      iconPath: iconPath,
      serviceName: serviceName,
      rawData: data,
    );
  }

  // ── Type resolution ────────────────────────────────────────────────────────

  static TransactionType _mapType(TransactionData data) {
    final cat = (data.category ?? '').toLowerCase();
    final isCredit = data.type.toLowerCase() == 'credit';

    // Card cashout (pos_cashouts → category "card_cashout"). Checked before the
    // generic debit fallback so it never lands on "Money Sent".
    if (cat.contains('cashout')) return TransactionType.cashout;

    if (cat.contains('airtime')) return TransactionType.airtimeTopup;
    if (cat.contains('data')) return TransactionType.dataPurchase;
    if (cat.contains('electric')) return TransactionType.utilityBill;
    if (cat.contains('cable') || cat.contains('tv')) {
      return TransactionType.cableTvSubscription;
    }
    if (cat.contains('bet')) return TransactionType.bettingFund;
    if (cat.contains('savings_deposit')) return TransactionType.savingsDeposit;
    if (cat.contains('savings_withdrawal')) {
      return TransactionType.savingsWithdrawal;
    }
    if (cat.contains('loan_disburse')) return TransactionType.loanReceived;
    if (cat.contains('loan_repay')) return TransactionType.loanRepayment;
    if (cat.contains('cashback')) return TransactionType.cashback;
    if (cat.contains('emtl')) return TransactionType.emtl;

    if (cat.contains('bill')) {
      final desc = data.description.toLowerCase();
      if (desc.contains('cable') ||
          desc.contains('dstv') ||
          desc.contains('gotv') ||
          desc.contains('startimes')) {
        return TransactionType.cableTvSubscription;
      }
      return TransactionType.utilityBill;
    }

    // transfer / collection / settlement / generic → direction decides
    return isCredit
        ? TransactionType.moneyReceived
        : TransactionType.moneySent;
  }

  // ── Helpers ────────────────────────────────────────────────────────────────

  /// Best-effort provider/network name for a bill row, used to pick a telco /
  /// cable logo. The business VAS ledger leaves recipient_name/sender_name blank
  /// and encodes the provider only inside the description ("Airtime — MTN/0803…"),
  /// so we parse it out of the description when the structured fields are empty.
  static String? _providerName(TransactionData data) {
    if (data.recipientName?.isNotEmpty == true) return data.recipientName;
    if (data.senderName?.isNotEmpty == true) return data.senderName;
    return _providerFromDescription(data.description);
  }

  /// Pulls "<Provider>" out of a "<Service> — <Provider>/<recipient>" narration
  /// (the format the business bill-payment ledger writes). Returns null when the
  /// description doesn't carry that shape.
  static String? _providerFromDescription(String description) {
    // The captured group excludes dashes so a hyphenated service label can't be
    // swept into the provider — it always lands on the token right before "/".
    final match = RegExp(r'[-—]\s*([^/—-]+?)\s*/').firstMatch(description);
    final provider = match?.group(1)?.trim();
    return (provider == null || provider.isEmpty) ? null : provider;
  }

  /// Pulls an 11-digit phone number out of a free-text description, used as the
  /// subtitle for airtime/data rows when no structured field carries it.
  static String? _extractPhone(String description) {
    final match = RegExp(r'\b(0\d{10})\b').firstMatch(description);
    return match?.group(1);
  }

  /// Very small bank-name sniffer for free-text narrations like
  /// "NIP/GTBANK/JOHN DOE". Returns the first known bank keyword found.
  static String? _extractBankName(String text) {
    final upper = text.toUpperCase();
    for (final bank in _knownBanks) {
      if (upper.contains(bank)) return _bankDisplay[bank] ?? bank;
    }
    return null;
  }

  static const List<String> _knownBanks = [
    'GTBANK',
    'GTB',
    'ACCESS',
    'ZENITH',
    'UBA',
    'FIRST BANK',
    'FIRSTBANK',
    'OPAY',
    'PALMPAY',
    'KUDA',
    'MONIEPOINT',
    'FCMB',
    'STERLING',
    'WEMA',
    'FIDELITY',
    'UNION',
    'STANBIC',
    'POLARIS',
    'KEYSTONE',
    'ECOBANK',
  ];

  static const Map<String, String> _bankDisplay = {
    'GTB': 'GTBank',
    'GTBANK': 'GTBank',
    'FIRSTBANK': 'First Bank',
  };
}
