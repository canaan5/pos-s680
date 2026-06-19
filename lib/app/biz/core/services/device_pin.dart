import 'package:kashpay_pos/app/contract/i_user_facade.dart';
import 'package:kashpay_pos/app/di/service_locator.dart';

/// Verifies the operator's transaction PIN against the POS device endpoint
/// (`POST /v1/business/pos/transaction-pin/verify`) before any money-movement
/// call.
///
/// The device VAS/transfer endpoints do NOT verify the body `transaction_pin`
/// server-side (the actor is nil on the device path — see backend
/// billpayment/service.go `purchase`), so this client-side gate is the
/// authoritative PIN check, mirroring the existing `confirm-transaction.dart`.
/// Throws on an incorrect PIN (or if verification is unavailable) so the calling
/// provider's purchase aborts before any debit and the UI surfaces the error.
Future<void> verifyDeviceTransactionPin(String pin) async {
  final ok = (await getIt<IUserFacade>().verifyPin(payload: {'pin': pin}))
      .fold((_) => false, (_) => true);
  if (!ok) {
    throw Exception('Incorrect transaction PIN');
  }
}
