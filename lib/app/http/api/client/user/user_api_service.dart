import 'dart:io';

import 'package:chopper/chopper.dart';
import 'package:http/io_client.dart' as http;
import 'package:kashpay_pos/app/env.dart';
import 'package:kashpay_pos/app/http/helper/converter.dart';
import 'package:kashpay_pos/app/http/helper/my-interceptor.dart';
import 'package:kashpay_pos/app/model/api-response.dart';
import 'package:kashpay_pos/app/model/service.dart';
import 'package:pretty_chopper_logger/pretty_chopper_logger.dart';

part 'user_api_service.chopper.dart';


// Device-facing POS API on the cashbridgepay backend. A physical terminal
// authenticates by hardware serial + device secret (no human JWT / X-Business-ID);
// the owning business is derived from the device token. All routes are rooted at
// ENV.deviceApi (/v1/business/pos). See
// backend/docs/pos_terminal_device_integration_milestones.md.
@ChopperApi(baseUrl: '${ENV.baseUrl}${ENV.deviceApi}')
abstract class UserApiService extends ChopperService {
  //******************************** AUTH / LIFECYCLE ********************************** */

  // First boot: bind a delivered terminal to its provisioned record using the
  // one-time activation code. Returns device_secret (once) + tokens + terminal.
  // body: { serial_number, activation_code }
  @Post(path: '/activate')
  Future<Response<Map<String, dynamic>>> activate(@body Map<String, dynamic> data);

  // Subsequent boots: authenticate with serial + stored device secret.
  // body: { serial_number, device_secret }
  @Post(path: '/auth')
  Future<Response<Map<String, dynamic>>> auth(@body Map<String, dynamic> data);

  // Exchange a device refresh token for a fresh access token.
  // body: { refresh_token }
  @Post(path: '/auth/refresh')
  Future<Response<Map<String, dynamic>>> refresh(@body Map<String, dynamic> data);

  // Reinstall bootstrap: ask what onboarding state this serial is in so the
  // device shows the right screen (activation code vs password restore).
  // body: { serial_number } → { exists, status, needs_activation, password_set, pin_set }
  @Post(path: '/auth/resolve')
  Future<Response<Map<String, dynamic>>> resolve(@body Map<String, dynamic> data);

  // Restore a lost device secret on an already-active terminal using the
  // operator's existing login password (after a reinstall wiped the secret).
  // body: { serial_number, password } → device_secret (once) + tokens + terminal
  @Post(path: '/auth/recover')
  Future<Response<Map<String, dynamic>>> recover(@body Map<String, dynamic> data);

  //******************************** OPERATOR CREDENTIALS ********************************** */

  // Onboarding (first boot, after activation): set the operator login password.
  // body: { password }
  @Post(path: '/credentials/password')
  Future<Response<Map<String, dynamic>>> setPassword(@body Map<String, dynamic> data);

  // Onboarding: set the 4-digit transaction PIN. body: { pin }
  @Post(path: '/credentials/pin')
  Future<Response<Map<String, dynamic>>> setPin(@body Map<String, dynamic> data);

  // The gate to the dashboard: verify the operator login password. body: { password }
  @Post(path: '/login')
  Future<Response<Map<String, dynamic>>> login(@body Map<String, dynamic> data);

  // Verify the transaction PIN before a money-movement action. body: { pin }
  @Post(path: '/transaction-pin/verify')
  Future<Response<Map<String, dynamic>>> verifyPin(@body Map<String, dynamic> data);

  //******************************** TERMINAL DATA ********************************** */

  // This terminal's own record (identity + status). Replaces legacy /dashboard.
  @Get(path: '/me')
  Future<Response<Map<String, dynamic>>> me();

  // The owning-business wallet balance (the account cashout/VAS debit).
  @Get(path: '/balance')
  Future<Response<Map<String, dynamic>>> balance();

  // The terminal's services menu (filtered by the admin service gate).
  @Get(path: '/menu')
  Future<Response<List<ServiceModel>>> menu();

  // This terminal's transaction history. queries: { limit, offset }
  @Get(path: '/transactions')
  Future<Response<Map<String, dynamic>>> transactions(@queryMap Map<String, dynamic> queries);

  // This terminal's UNIFIED history feed (VAS + transfers + cashouts) in the
  // business TransactionData shape. The converter unwraps `data`, so the body is
  // the row array. queries: { page, limit }
  @Get(path: '/history')
  Future<Response<dynamic>> history(@queryMap Map<String, dynamic> queries);

  // Report this terminal's current GPS fix, answering an owner's request_location
  // pull (the business app's "refresh location"). body: { latitude, longitude,
  // accuracy } — any may be null when the device couldn't get a fix.
  @Post(path: '/location')
  Future<Response<Map<String, dynamic>>> reportLocation(@body Map<String, dynamic> data);

  //******************************** CARD CASHOUT (ISO 8583) ********************************** */

  // Native card cashout. body carries the EMV/track data captured by the
  // reader: { idempotency_key, amount_minor, fee_minor, pan, track2, pin_block,
  // expiry, icc_data, processor? }.
  @Post(path: '/cashouts')
  Future<Response<Map<String, dynamic>>> cashOut(@body Map<String, dynamic> data);

  //******************************** REMOTE KEY INJECTION ********************************** */

  // RKI: the terminal's TID/MID + TMK/TSK/TPK enciphered under the firmware
  // transport key (comKey). processor optional (routing resolves when empty).
  @Get(path: '/keys')
  Future<Response<Map<String, dynamic>>> keyDownload(@Query('processor') String processor);

  //******************************** OTA / REALTIME ********************************** */

  // Whether a newer published build is available for this device family.
  // version_code (build number) is the authoritative comparator; app_key
  // selects the device family's release set.
  @Get(path: '/app-update')
  Future<Response<Map<String, dynamic>>> appUpdate(
    @Query('version') String version,
    @Query('version_code') int versionCode,
    @Query('app_key') String appKey,
  );

  // Centrifugo connection token + the terminal's print_/inflow_ channels + url.
  @Get(path: '/ws-token')
  Future<Response<Map<String, dynamic>>> webToken();


  static UserApiService create() {
    Uri uri = Uri.parse('${ENV.baseUrl}${ENV.deviceApi}');

    final client = ChopperClient(
      baseUrl: uri,
      client: http.IOClient(
        HttpClient()..connectionTimeout = const Duration(seconds: 60),
      ),
      services: [
        _$UserApiService(),
      ],
      converter: const JsonSerializableConverter({
        ServiceModel: ServiceModel.fromJsonFactory,
      }),
      errorConverter: const JsonSerializableConverter({
        ApiResponse: ApiResponse.fromJsonFactory,
      }),
      interceptors: [
        MyInterceptor(),
        CurlInterceptor(),
        PrettyChopperLogger(level: ENV.appDebug ? Level.body : Level.none),
      ],
    );

    return _$UserApiService(client);
  }
}
