import 'dart:async';

import 'package:chopper/chopper.dart';
import 'package:dio/dio.dart' as Dio;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:kashpay_pos/app/di/service_locator.dart';
import 'package:kashpay_pos/app/env.dart';
import 'package:kashpay_pos/app/http/api/client/user/user_api_service.dart';
import 'package:kashpay_pos/app/prefs.dart';
import 'package:kashpay_pos/app/router.dart';
import 'package:kashpay_pos/app/utils/app.dart';


// Attaches the device access token to every request and, on a 401, silently
// re-authenticates the terminal (refresh token → device-secret re-auth) and
// retries once. If the terminal can no longer authenticate itself, it falls
// back to the activation screen. The terminal never prompts a human for
// credentials — re-auth is unattended.
class MyInterceptor implements Interceptor {

  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  // Static so a single in-flight re-auth is shared across the (const) instances
  // and doesn't violate Interceptor's @immutable contract.
  static bool _refreshing = false;

  Future<String?> _read(String key) => _storage.read(
        key: key,
        iOptions: AppUtil.getIOSOptions(),
        aOptions: AppUtil.getAndroidOptions(),
      );

  Future<void> _write(String key, String value) => _storage.write(
        key: key,
        value: value,
        iOptions: AppUtil.getIOSOptions(),
        aOptions: AppUtil.getAndroidOptions(),
      );

  @override
  FutureOr<Response<BodyType>> intercept<BodyType>(Chain<BodyType> chain) async {

    var request = chain.request;

    request = applyHeaders(request, {
      Dio.Headers.contentTypeHeader: Dio.Headers.jsonContentType,
      Dio.Headers.acceptHeader: Dio.Headers.jsonContentType,
      // Version headers drive the backend's hard 426 version gate: the device
      // family (X-App-Key) and its build number (X-App-Version-Code). Read
      // synchronously from prefs (stamped at startup by UpdateService.init).
      'X-App-Key': ENV.posAppKey,
      'X-App-Version': Prefs.getString(Prefs.version) ?? '',
      'X-App-Version-Code': Prefs.getString(Prefs.versionCode) ?? '',
    });

    final token = await _read(Prefs.accessToken);
    if (token != null && token.isNotEmpty) {
      request = applyHeader(request, 'Authorization', 'Bearer $token');
    }

    var response = await chain.proceed(request);

    // Don't try to re-auth on the auth endpoints themselves (avoids recursion).
    final path = request.url.toString();
    final isAuthRoute = path.contains('/auth') || path.contains('/activate');

    // 426 Upgrade Required: the build is below the published version floor.
    // Route to the blocking update gate, which resolves + installs the new
    // build. /app-update itself is un-gated, so it never returns 426.
    if (response.statusCode == 426) {
      router.go('/app-update');
      return response;
    }

    // 403 TERMINAL_BLOCKED: the business owner suspended/decommissioned this
    // device. The backend gates EVERY device request on the terminal's status,
    // so this can surface on any endpoint — including the first call after the
    // device reconnects (when it was offline for the realtime block push). End
    // the session and route back to activation; re-auth would only loop since a
    // blocked terminal is rejected at the auth chokepoint too.
    if (response.statusCode == 403 && _isBlocked(response)) {
      await _clearSession();
      router.go('/activate');
      return response;
    }

    if (response.statusCode == 401 && !isAuthRoute) {
      final fresh = await _silentReauth();
      if (fresh != null) {
        request = applyHeader(request, 'Authorization', 'Bearer $fresh');
        response = await chain.proceed(request);
      } else {
        router.go('/activate');
      }
    }

    return response;
  }

  // True when an error response is the owner-block (403 with code
  // TERMINAL_BLOCKED). Reads the decoded error body / raw string defensively
  // since the typed body is null on a non-2xx response.
  bool _isBlocked<BodyType>(Response<BodyType> response) {
    final raw = (response.error ?? response.bodyString).toString();
    return raw.contains('TERMINAL_BLOCKED');
  }

  // Clears the device session tokens so a blocked terminal stops sending an
  // authenticated (and rejected) request on every call. The device_secret is
  // intentionally kept so the terminal can re-authenticate if the owner later
  // unblocks it.
  Future<void> _clearSession() async {
    final io = AppUtil.getIOSOptions();
    final ao = AppUtil.getAndroidOptions();
    await _storage.delete(key: Prefs.accessToken, iOptions: io, aOptions: ao);
    await _storage.delete(key: Prefs.refreshToken, iOptions: io, aOptions: ao);
    Prefs.setString(Prefs.accessToken, '');
    Prefs.setInt(Prefs.loginAt, 0);
  }

  // Refresh token first, then a full device-secret re-auth. Returns a fresh
  // access token on success (persisting the new tokens), else null.
  Future<String?> _silentReauth() async {
    if (_refreshing) return null;
    _refreshing = true;
    try {
      final api = getIt<UserApiService>();

      final refresh = await _read(Prefs.refreshToken);
      if (refresh != null && refresh.isNotEmpty) {
        final t = await _persistTokens(await api.refresh({'refresh_token': refresh}));
        if (t != null) return t;
      }

      final serial = await _read(Prefs.serial);
      final secret = await _read(Prefs.deviceSecret);
      if (serial != null && serial.isNotEmpty && secret != null && secret.isNotEmpty) {
        final t = await _persistTokens(await api.auth({'serial_number': serial, 'device_secret': secret}));
        if (t != null) return t;
      }

      return null;
    } catch (_) {
      return null;
    } finally {
      _refreshing = false;
    }
  }

  // Extracts + persists tokens from an /auth or /auth/refresh response.
  Future<String?> _persistTokens(Response response) async {
    if (!response.isSuccessful) return null;
    final body = response.body;
    if (body is! Map) return null;
    final data = (body['data'] ?? body) as Map;
    final access = data['access_token']?.toString();
    final refresh = data['refresh_token']?.toString();
    if (access == null || access.isEmpty) return null;
    await _write(Prefs.accessToken, access);
    if (refresh != null && refresh.isNotEmpty) {
      await _write(Prefs.refreshToken, refresh);
    }
    return access;
  }
}
