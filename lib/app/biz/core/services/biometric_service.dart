import 'dart:io';
import 'package:local_auth/local_auth.dart';

/// Wraps [LocalAuthentication] with platform-aware helpers.
class BiometricService {
  final LocalAuthentication _auth = LocalAuthentication();

  /// Returns true if the device supports and has enrolled biometrics.
  Future<bool> isAvailable() async {
    try {
      final canCheck = await _auth.canCheckBiometrics;
      final isDeviceSupported = await _auth.isDeviceSupported();
      if (!canCheck || !isDeviceSupported) return false;

      final available = await _auth.getAvailableBiometrics();
      return available.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  /// Returns the display label based on platform and enrolled biometrics.
  Future<String> getBiometricLabel() async {
    if (Platform.isIOS) {
      try {
        final available = await _auth.getAvailableBiometrics();
        if (available.contains(BiometricType.face)) {
          return 'Log in with Face ID';
        }
        if (available.contains(BiometricType.fingerprint)) {
          return 'Log in with Touch ID';
        }
      } catch (_) {}
      return 'Log in with Biometrics';
    }
    // Android
    return 'Log in with Fingerprint';
  }

  /// Prompts biometric authentication and returns true on success.
  ///
  /// [reason] is the message shown in the system biometric prompt. Defaults to
  /// the sign-in copy; pass a transaction-specific reason when gating a payment.
  Future<bool> authenticate({
    String reason = 'Authenticate to sign in to Cashbridge Pay',
  }) async {
    try {
      return await _auth.authenticate(
        localizedReason: reason,
        options: const AuthenticationOptions(
          biometricOnly: true,
          stickyAuth: true,
        ),
      );
    } catch (_) {
      return false;
    }
  }
}
