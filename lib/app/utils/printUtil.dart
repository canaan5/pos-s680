import 'package:intl/intl.dart';
import 'package:kashpay_pos/app/model/transaction.dart';
import 'package:kashpay_pos/app/model/user.dart';
import 'package:kashpay_pos/app/utils/utils.dart';



class PrintUtil {

  static Map<String, dynamic> cashoutPrintData(UserModel user, TransactionModel transaction,
      {bool adminPrint = false, String address = '', String agent = ''}) {
    final cFormatter = NumberFormat.simpleCurrency(name: 'NGN', decimalDigits: 2);
    final meta = transaction.meta;
    // Normalise every value to a string and never leak a literal `null` onto the
    // receipt — fields the device/switch didn't supply come through as '' and the
    // native printer skips empty rows entirely (see PrintManager.printCashout).
    String s(dynamic v) => v?.toString() ?? '';
    final expireRaw = s(meta['expireDate']);
    return {
      'agent_name': adminPrint ? agent : user.businessName.isNotEmpty ? user.businessName : user.name,
      'success': transaction.responseCode == "00",
      'response_code': s(transaction.responseCode),
      'response_message': s(transaction.responseMsg),
      'tid': s(meta['tid']),
      'mid': s(meta['mid']),
      'pan': s(meta['pan']),
      'name': s(meta['holderName']),
      'date': parseDate(transaction.createdAt),
      'card_type': s(meta['cardType']),
      'aid': s(meta['aid']),
      'amount': cFormatter.format(transaction.amount),
      'stan': s(transaction.stan),
      'rrn': s(transaction.reference),
      'auth_id': s(meta['authCode']),
      'expiry_date': expireRaw.length >= 4 ? expiryDate(expireRaw) : '',
      // Backend cashout record id — the reference an agent quotes to support for a
      // dispute/requery (distinct from the switch RRN shown in the body).
      'reference': s(meta['cashout_id']),
      'address': adminPrint ? address : user.address,
    };
  }

  static Map<String, dynamic> transactionPrintData(UserModel user, TransactionModel transaction, String tid,
      {bool adminPrint = false, String address = '', String agent = ''}) {
    final cFormatter = NumberFormat.simpleCurrency(name: 'NGN', decimalDigits: 2);

    return {
      'agent_name': adminPrint ? agent : user.businessName.isNotEmpty ? user.businessName : user.name,
      'status': transaction.status,
      'tid': tid,
      'reference': transaction.reference,
      'date': parseDate(transaction.createdAt),
      'type': transaction.service.name,
      'recipient': maskString(transaction.recipient),
      'account_name': transaction.accountName,
      'bank': transaction.bankName,
      'token': transaction.powerToken,
      'info': transaction.info,
      'provider': transaction.provider,
      'amount': cFormatter.format(transaction.amount),
      'address': adminPrint ? address : user.address,
    };
  }

  /// Generates print data for Print Manager reports
  ///
  /// Format:
  /// - Header with agent name and address
  /// - Filter type (EOD/EOW/EOM) and print date
  /// - Stats: Total count and total amount
  /// - Transaction list: Each transaction on one line (service, amount, status, date)
  static Map<String, dynamic> printManagerReportData(UserModel user, List<Map<String, dynamic>> transactions,
      String filterType, int totalCount, double totalAmount,
      {bool adminPrint = false, String address = '', String agent = ''}) {
    final cFormatter = NumberFormat.simpleCurrency(name: 'NGN', decimalDigits: 2);
    final now = DateTime.now();
    final printDate = DateFormat('yyyy-MM-dd hh:mm:ss').format(now);

    return {
      'agent_name': adminPrint ? agent : user.businessName.isNotEmpty ? user.businessName : user.name,
      'address': adminPrint ? address : user.address,
      'filter_type': filterType,
      'print_date': printDate,
      'total_count': totalCount,
      'total_amount': cFormatter.format(totalAmount),
      'transactions': transactions.map((transaction) => {
        'service': transaction['service'],
        'amount': cFormatter.format(transaction['amount']),
        'status': transaction['status'],
        'date': transaction['date'],
      }).toList(),
    };
  }
}
