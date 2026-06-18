import 'package:dartz/dartz.dart';
import 'package:kashpay_pos/app/model/transaction.dart';

import '../model/service.dart';
import 'core/failures.dart';

// Device-facing POS API contract (cashbridgepay /v1/business/pos/*). The
// terminal authenticates by hardware serial + device secret; identity/business
// are derived server-side from the device token.
abstract class IUserFacade {
  // --- Auth / lifecycle ---

  // First boot: bind to the provisioned record with the one-time code.
  // payload: { serial_number, activation_code } → { device_secret, tokens, terminal }
  Future<Either<ServerFailure, Map<String, dynamic>>> activate({required Map<String, dynamic> payload});

  // Subsequent boots: serial + device secret → tokens + terminal.
  Future<Either<ServerFailure, Map<String, dynamic>>> auth({required Map<String, dynamic> payload});

  // Exchange a device refresh token for a fresh access token.
  Future<Either<ServerFailure, Map<String, dynamic>>> refresh({required Map<String, dynamic> payload});

  // Reinstall bootstrap: resolve a serial's onboarding state so the device can
  // show the activation-code screen or the password-restore screen.
  // payload: { serial_number } → { exists, status, needs_activation, password_set, pin_set }
  Future<Either<ServerFailure, Map<String, dynamic>>> resolve({required Map<String, dynamic> payload});

  // Restore a lost device secret on an already-active terminal using the
  // operator's existing login password. payload: { serial_number, password }
  // → { device_secret, tokens, terminal }
  Future<Either<ServerFailure, Map<String, dynamic>>> recover({required Map<String, dynamic> payload});

  // --- Operator credentials (onboarding + login gate) ---

  // Onboarding: set the operator login password. payload: { password }
  Future<Either<ServerFailure, Map<String, dynamic>>> setPassword({required Map<String, dynamic> payload});

  // Onboarding: set the 4-digit transaction PIN. payload: { pin }
  Future<Either<ServerFailure, Map<String, dynamic>>> setPin({required Map<String, dynamic> payload});

  // Gate to the dashboard: verify the operator login password. payload: { password }
  Future<Either<ServerFailure, Map<String, dynamic>>> login({required Map<String, dynamic> payload});

  // Verify the transaction PIN before money moves. payload: { pin }
  Future<Either<ServerFailure, Map<String, dynamic>>> verifyPin({required Map<String, dynamic> payload});

  // --- Terminal data ---

  // The terminal's own record (identity + status). Replaces legacy /dashboard.
  Future<Either<ServerFailure, Map<String, dynamic>>> me();

  // The owning-business wallet balance.
  Future<Either<ServerFailure, Map<String, dynamic>>> balance();

  // The terminal's services menu (deviceId retained for call-site compat; unused).
  Future<Either<ServerFailure, List<ServiceModel>>> services({String deviceId});

  // The terminal's transaction history, mapped into TransactionModel for display.
  Future<Either<ServerFailure, List<TransactionModel>>> history({required Map<String, String> queries});

  // --- Cashout / keys / OTA / realtime ---

  Future<Either<ServerFailure, Map<String, dynamic>>> cashOut({required Map<String, dynamic> payload});

  // Remote Key Injection. processor optional (routing resolves when empty).
  Future<Either<ServerFailure, Map<String, dynamic>>> keyDownload({String processor});

  // OTA check: reports whether a newer published build exists for this device
  // family (compared by versionCode / build number).
  Future<Either<ServerFailure, Map<String, dynamic>>> appUpdate({
    required String version,
    required int versionCode,
    required String appKey,
  });

  // Centrifugo connection token + channels + url.
  Future<Either<ServerFailure, Map<String, dynamic>>> webToken();

  // Report this terminal's current GPS fix, answering an owner's request_location
  // pull. payload: { latitude, longitude, accuracy } (any may be null).
  Future<Either<ServerFailure, Map<String, dynamic>>> reportLocation({required Map<String, dynamic> payload});
}
