import 'package:flutter/foundation.dart';

/// App-wide configuration constants for the business app
class AppConfig {
  AppConfig._();

  /// Base URL for API calls — the POS DEVICE API root (not the mobile root).
  /// The ported business VAS/transfer services hit /bills/* and /transfer/*
  /// under this, authenticated by the terminal's device token (no X-Business-ID,
  /// no HMAC). Business is derived from the token server-side.
  static const String baseUrl = 'https://api.cashbridgepay.com/v1/business/pos';

  /// API version prefix
  static const String apiVersion = '/v1';

  /// Mobile API prefix
  static const String mobileApiPrefix = '$apiVersion/mobile';

  /// Auth API endpoints (shared with personal app)
  static const String authEndpoint = '$mobileApiPrefix/auth';

  /// Business API endpoints
  static const String businessEndpoint = '$mobileApiPrefix/business';

  /// Device-API base. POS terminal endpoints (activate / auth / keys / cashouts)
  /// live under /v1/business (device-token authed), not /v1/mobile (user JWT).
  ///
  /// SoftPOS keys are provisioned via per-device asymmetric RKI (the device's
  /// own hardware-backed key pair), so there is NO shared transport secret to
  /// configure — nothing key-related is baked into the build.
  static String get deviceBaseUrl =>
      baseUrl.replaceFirst('/v1/mobile', '/v1/business');

  /// Connection timeouts (in milliseconds)
  static const int connectTimeout = 30000;
  static const int receiveTimeout = 30000;
  static const int sendTimeout = 30000;

  /// Token storage keys (shared namespace with personal app)
  static const String accessTokenKey = 'access_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String userIdKey = 'user_id';
  static const String sessionTokenKey = 'session_token';
  static const String lastUserNameKey = 'last_user_name';
  static const String lastUserPhoneKey = 'last_user_phone';
  static const String lastUserPhotoKey = 'last_user_photo';
  static const String loginPasscodeKey = 'login_passcode';
  static const String transactionPinKey = 'transaction_pin';
  static const String biometricLoginEnabledKey = 'biometric_login_enabled';

  /// Credentials persisted at login for HMAC request signing.
  /// SecurityInterceptor reads these to build X-Request-Signature on
  /// POST/PUT/DELETE — all three must be present or signed requests fail.
  static const String userPhoneKey = 'user_phone';
  static const String userAccountKey = 'user_account';
  static const String userSecretKey = 'user_secret';

  /// Business-specific storage keys
  static const String activeBusinessIdKey = 'active_business_id';
  static const String activeBusinessNameKey = 'active_business_name';

  /// Per-business draft of the KYC verification form. The key is suffixed
  /// with the business ID so multiple businesses on the same device each
  /// keep their own in-progress submission until it lands on the backend.
  static const String verificationDraftKeyPrefix = 'verification_draft_';

  /// Environment detection — true for any debug build, false for release/profile.
  /// Used to gate verbose API logging.
  static bool get isDevelopment => kDebugMode;
  static bool get isProduction => !isDevelopment;
}
