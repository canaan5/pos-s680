import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:kashpay_pos/app/di/service_locator.dart';
import 'package:kashpay_pos/app/env.dart';
import 'package:kashpay_pos/app/http/api/client/user/user_api_service.dart';
import 'package:kashpay_pos/app/prefs.dart';
import 'package:kashpay_pos/app/router.dart';
import 'package:kashpay_pos/app/utils/app.dart';

/// POS replacement for the business app's `dio_provider`. The business version
/// wired a JWT auth interceptor + X-Business-ID + HMAC signing — none of which
/// the device API uses. This provides a Dio that talks to the POS device API
/// (`/v1/business/pos`) with the terminal's bearer token only, mirroring the
/// chopper `MyInterceptor` (token attach, version headers, 401/403/426 handling)
/// so the ported VAS/transfer/history features behave identically to the rest of
/// the firmware.
///
/// Business is derived from the device token server-side, so there is NO
/// X-Business-ID header and NO request signing here.

/// Reuse the POS app's global navigator key so ported business screens that
/// navigate via `navigatorKey` resolve against the live go_router navigator.
final GlobalKey<NavigatorState> navigatorKey = AppUtil.navigatorKey;

final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: '${ENV.baseUrl}${ENV.deviceApi}', // https://api.cashbridgepay.com/v1/business/pos
      connectTimeout: const Duration(seconds: 60),
      receiveTimeout: const Duration(seconds: 60),
      sendTimeout: const Duration(seconds: 60),
      contentType: 'application/json',
    ),
  );
  dio.interceptors.add(_DeviceAuthInterceptor(dio));
  // Unwrap the standard {success, message, data} envelope for the ported
  // /transfer/* endpoints only. Their retrofit models (BankResponse,
  // ValidateAccountResponse, …) and the manual username flow were ported from
  // the personal/business app — whose Dio unwraps globally — so they parse the
  // INNER payload. The POS-native VAS stack (/bills/*) and the /history feed
  // instead model the envelope directly (e.g. TVProvidersResponse reads the
  // `data` key), so they must NOT be unwrapped — hence the path scope.
  dio.interceptors.add(_TransferEnvelopeUnwrapper());
  return dio;
});

/// Unwraps `{success, message, data}` into just `data` for `/transfer/*`
/// responses, mirroring the global unwrapper the personal/business apps run.
/// Scoped by path so the envelope-aware VAS/history parsers are left intact.
class _TransferEnvelopeUnwrapper extends Interceptor {
  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    if (response.requestOptions.uri.path.contains('/transfer')) {
      final body = response.data;
      if (body is Map<String, dynamic> && body.containsKey('data')) {
        response.data = body['data'];
      }
    }
    super.onResponse(response, handler);
  }
}

/// Attaches the device token + version headers, and on 401 silently re-auths the
/// terminal (refresh token → device-secret) and retries once — the Dio analogue
/// of `MyInterceptor` on the chopper path. Reuses the same secure-storage keys
/// and the chopper `UserApiService` for re-auth so there is one source of truth
/// for the device session.
class _DeviceAuthInterceptor extends Interceptor {
  _DeviceAuthInterceptor(this._dio);

  final Dio _dio;
  static const FlutterSecureStorage _storage = FlutterSecureStorage();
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
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    options.headers['X-App-Key'] = ENV.posAppKey;
    options.headers['X-App-Version'] = Prefs.getString(Prefs.version) ?? '';
    options.headers['X-App-Version-Code'] =
        Prefs.getString(Prefs.versionCode) ?? '';
    final token = await _read(Prefs.accessToken);
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final response = err.response;
    final path = err.requestOptions.uri.toString();
    final isAuthRoute = path.contains('/auth') || path.contains('/activate');

    // Below the published version floor — route to the blocking update gate.
    if (response?.statusCode == 426) {
      router.go('/app-update');
      return handler.next(err);
    }

    // Owner suspended/decommissioned this terminal — end the session.
    if (response?.statusCode == 403 &&
        '${response?.data}'.contains('TERMINAL_BLOCKED')) {
      await _clearSession();
      router.go('/activate');
      return handler.next(err);
    }

    if (response?.statusCode == 401 && !isAuthRoute) {
      final fresh = await _silentReauth();
      if (fresh != null) {
        try {
          final opts = err.requestOptions;
          opts.headers['Authorization'] = 'Bearer $fresh';
          final retry = await _dio.fetch<dynamic>(opts);
          return handler.resolve(retry);
        } catch (_) {
          // fall through to surfacing the original error
        }
      } else {
        router.go('/activate');
      }
    }

    handler.next(err);
  }

  Future<void> _clearSession() async {
    final io = AppUtil.getIOSOptions();
    final ao = AppUtil.getAndroidOptions();
    await _storage.delete(key: Prefs.accessToken, iOptions: io, aOptions: ao);
    await _storage.delete(key: Prefs.refreshToken, iOptions: io, aOptions: ao);
    Prefs.setString(Prefs.accessToken, '');
    Prefs.setInt(Prefs.loginAt, 0);
  }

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
      if (serial != null &&
          serial.isNotEmpty &&
          secret != null &&
          secret.isNotEmpty) {
        final t = await _persistTokens(
            await api.auth({'serial_number': serial, 'device_secret': secret}));
        if (t != null) return t;
      }
      return null;
    } catch (_) {
      return null;
    } finally {
      _refreshing = false;
    }
  }

  Future<String?> _persistTokens(dynamic response) async {
    try {
      if (response.isSuccessful != true) return null;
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
    } catch (_) {
      return null;
    }
  }
}
