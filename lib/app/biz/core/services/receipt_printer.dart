import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kashpay_pos/app/model/service.dart';
import 'package:kashpay_pos/app/model/transaction.dart';
import 'package:kashpay_pos/app/provider/user.dart';
import 'package:kashpay_pos/app/utils/printUtil.dart';

/// Prints a VAS/transfer receipt on the terminal's thermal printer, reusing the
/// exact native `print-transaction` channel + [PrintUtil.transactionPrintData]
/// the cashout receipt path uses. Builds a [TransactionModel] from a ported flow
/// (airtime/data/cable/electricity/betting/transfer) and reads the agent
/// identity (business name / address / TID) from the POS [userProvider].
///
/// Best-effort: a missing printer/permission throws on the native side; callers
/// wrap in try/catch so a print failure never blocks the success screen.
Future<void> printDeviceReceipt(
  WidgetRef ref, {
  required String serviceName,
  required String status,
  required String reference,
  required double amount,
  String slug = '',
  String createdAt = '',
  String recipient = '',
  String provider = '',
  String accountName = '',
  String bankName = '',
  String token = '',
  String info = '',
}) async {
  final user = ref.read(userProvider);
  final txn = TransactionModel(
    service: ServiceModel(slug: slug, name: serviceName),
    status: status,
    reference: reference,
    amount: amount,
    createdAt: createdAt,
    recipient: recipient,
    provider: provider,
    accountName: accountName,
    bankName: bankName,
    powerToken: token,
    info: info,
  );
  await UserProvider.methodChannel.invokeMethod(
    'print-transaction',
    PrintUtil.transactionPrintData(user, txn, user.tid),
  );
}

/// Reprints a card cashout on the terminal's thermal printer using the SAME
/// native `print-cashout` channel + [PrintUtil.cashoutPrintData] the live
/// post-cashout receipt uses, so a reprint from history carries the full card
/// detail (card type, masked PAN, STAN, RRN, auth code, response) rather than
/// the bare VAS/transfer template. Card fields come from the `/history` row's
/// `metadata`; TID/MID fall back to this terminal's identity.
///
/// Best-effort: a missing printer/permission throws on the native side; callers
/// wrap in try/catch so a print failure never blocks the screen.
Future<void> printCashoutDeviceReceipt(
  WidgetRef ref, {
  required double amount,
  required double fee,
  required String status,
  required String reference,
  required String createdAt,
  String stan = '',
  String authCode = '',
  String responseCode = '',
  String cardType = '',
  String pan = '',
  String holderName = '',
  String cashoutId = '',
}) async {
  final user = ref.read(userProvider);
  final txn = TransactionModel(
    service: ServiceModel(slug: 'cashoutwithdrawal', name: 'CASHOUT/WITHDRAWAL'),
    status: status,
    reference: reference,
    amount: amount,
    charge: fee,
    stan: stan,
    responseCode: responseCode,
    accountName: holderName,
    createdAt: createdAt,
    // camelCase keys are what cashoutPrintData reads; TID/MID aren't carried on
    // the history row, so source them from the terminal identity.
    meta: {
      'tid': user.tid,
      'mid': user.mid,
      'pan': pan,
      'cardType': cardType,
      'holderName': holderName,
      'authCode': authCode,
      'auth_code': authCode,
      'cashout_id': cashoutId,
    },
  );
  await UserProvider.methodChannel.invokeMethod(
    'print-cashout',
    PrintUtil.cashoutPrintData(user, txn),
  );
}
