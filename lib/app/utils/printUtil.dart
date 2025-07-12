import 'package:intl/intl.dart';
import 'package:kashpay_pos/app/model/transaction.dart';
import 'package:kashpay_pos/app/model/user.dart';
import 'package:kashpay_pos/app/utils/utils.dart';



class PrintUtil {

  static Map<String, dynamic> cashoutPrintData(UserModel user, TransactionModel transaction,
      {bool adminPrint = false, String address = '', String agent = ''}) {
    final cFormatter = NumberFormat.simpleCurrency(name: 'NGN', decimalDigits: 2);
    return {
      'agent_name': adminPrint ? agent : user.businessName.isNotEmpty ? user.businessName : user.name,
      'success': transaction.responseCode == "00",
      'response_code': transaction.responseCode,
      'response_message': transaction.responseMsg,
      'tid': transaction.meta['tid'],
      'pan': transaction.meta['pan'],
      'name': transaction.meta['holderName'],
      'date': DateFormat('yyyy-MM-dd hh:mm:ss').format(DateTime.parse(transaction.createdAt)),
      'card_type': transaction.meta['cardType'] ?? '',
      'aid': transaction.meta['aid'],
      'amount': cFormatter.format(transaction.amount),
      'stan': transaction.stan,
      'rrn': transaction.reference,
      'auth_id': transaction.meta['authCode'],
      'expiry_date': transaction.meta['expireDate'] != null ? expiryDate(transaction.meta['expireDate']) : '',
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
