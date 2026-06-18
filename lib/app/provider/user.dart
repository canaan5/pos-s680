import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:kashpay_pos/app/contract/core/failures.dart';
import 'package:kashpay_pos/app/contract/i_user_facade.dart';
import 'package:kashpay_pos/app/di/service_locator.dart';
import 'package:kashpay_pos/app/env.dart';
import 'package:kashpay_pos/app/model/setting.dart';
import 'package:kashpay_pos/app/model/user.dart';
import 'package:kashpay_pos/app/prefs.dart';
import 'package:kashpay_pos/app/provider/loading.dart';
import 'package:kashpay_pos/app/utils/app-dialog.dart';
import 'package:kashpay_pos/main.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toastification/toastification.dart';

import '../screen/transaction-detail.dart';
import '../utils/app.dart';
import '../utils/websocket-service.dart';


final userProvider = StateNotifierProvider<UserProvider, UserModel>((ref) => UserProvider(UserModel()));

class UserProvider extends StateNotifier<UserModel> {
  UserProvider(UserModel? initialLoading) : super(initialLoading ?? UserModel());

  static const MethodChannel methodChannel = MethodChannel('com.teqpace.kashpay_pos/method-channel');
  static const BasicMessageChannel<dynamic> eventChannel = BasicMessageChannel(
      'com.teqpace.kashpay_pos/event-channel', JSONMessageCodec());


  void saveUser(UserModel data) {

    var name = data.name.trim().split(RegExp(r'\s+'));
    var otherNames = name.length > 2 ? "${name[1]} ${name[2]}" : (name.length > 1 ? name[1] : '');

    // assign id
    data = data.copyWith(id: 1, isLoggedIn: true, otherNames: otherNames);

    final box = objectBox.store.box<UserModel>();
    box.removeAll();

    log("Saving::: $data");
    box.put(data);

    state = data;

    setAuth(true);
  }

  setUser() async {
    final box = objectBox.store.box<UserModel>();
    if ( box.count() > 0 ) {
      print('reinstating users');
      state = box.getAll().first;
      log(state.toString());
    }
  }

  // Save the terminal identity returned by /auth or /activate (after the device
  // tokens have been written to secure storage by the caller).
  void saveAuth(Map<String, dynamic> data, String serial) {
    final terminal = (data['terminal'] ?? const {}) as Map;
    final name = (terminal['business_name'] ?? '').toString();
    saveUser(UserModel(
      id: 1,
      isLoggedIn: true,
      serial: serial,
      name: name,
      businessName: name,
      tid: (terminal['terminal_id'] ?? '').toString(),
      mid: (terminal['merchant_id'] ?? '').toString(),
      terminalStatus: (terminal['status'] ?? '').toString(),
    ));
  }

  // Terminal identity from GET /me.
  void onTerminal(Map<String, dynamic> data) {
    state = state.copyWith(
      tid: (data['terminal_id'] ?? state.tid).toString(),
      mid: (data['merchant_id'] ?? state.mid).toString(),
      serial: (data['serial_number'] ?? state.serial).toString(),
      businessName: (data['business_name'] ?? state.businessName).toString(),
      terminalStatus: (data['status'] ?? state.terminalStatus).toString(),
    );
  }

  // Owning-business wallet balance from GET /balance.
  void applyBalance(Map<String, dynamic> data) {
    state = state.copyWith(
      accountNumber: (data['account_number'] ?? state.accountNumber).toString(),
      balance: double.tryParse('${data['balance']}') ?? state.balance,
      bank: (data['currency'] ?? state.bank).toString(),
      wallet: data,
    );
  }

  // Recent transactions for the home dashboard's history card. The home screen
  // renders from user.transactions, so pull the latest page into state (the
  // history screen keeps its own paginated list and is unaffected).
  Future<void> loadTransactions() async {
    final res = await getIt<IUserFacade>()
        .history(queries: {'page': '1', 'perPage': '25'});
    res.fold((_) {}, (items) {
      state = state.copyWith(transactions: items);
    });
  }

  // Persist the device session (tokens + secret) to secure storage and save the
  // terminal identity. Called after a successful /activate or /auth. The
  // device_secret is returned ONCE (by /activate) and is the terminal's
  // long-lived credential; tokens are short-lived.
  Future<void> storeSession(Map<String, dynamic> data, String serial) async {
    const storage = FlutterSecureStorage();
    final io = AppUtil.getIOSOptions();
    final ao = AppUtil.getAndroidOptions();

    final access = data['access_token']?.toString();
    final refresh = data['refresh_token']?.toString();
    final secret = data['device_secret']?.toString();

    if (access != null && access.isNotEmpty) {
      await storage.write(key: Prefs.accessToken, value: access, iOptions: io, aOptions: ao);
    }
    if (refresh != null && refresh.isNotEmpty) {
      await storage.write(key: Prefs.refreshToken, value: refresh, iOptions: io, aOptions: ao);
    }
    if (secret != null && secret.isNotEmpty) {
      await storage.write(key: Prefs.deviceSecret, value: secret, iOptions: io, aOptions: ao);
    }
    await storage.write(key: Prefs.serial, value: serial, iOptions: io, aOptions: ao);

    Prefs.setBool(Prefs.activated, true);
    Prefs.setBool(Prefs.firstTime, false);

    saveAuth(data, serial);
  }

  // Silent device-secret authentication (subsequent boots / re-auth). Returns
  // true and stores the new session on success.
  Future<bool> authenticate(String serial, String secret) async {
    final res = await getIt<IUserFacade>().auth(
      payload: {'serial_number': serial, 'device_secret': secret},
    );

    Map<String, dynamic>? data;
    res.fold((_) => data = null, (env) => data = (env['data'] ?? env) as Map<String, dynamic>);
    if (data == null) return false;

    await storeSession(data!, serial);
    return true;
  }

  // Resolve a serial's onboarding state so the activation screen can choose its
  // mode: first-time activation (code) vs restore (existing password). Returns
  // null on a network/server error (the screen then falls back to activation).
  Future<Map<String, dynamic>?> resolve(String serial) async {
    final res = await getIt<IUserFacade>().resolve(
      payload: {'serial_number': serial},
    );
    Map<String, dynamic>? data;
    res.fold((_) => data = null, (env) => data = (env['data'] ?? env) as Map<String, dynamic>);
    return data;
  }

  // Restore a lost device secret on an already-active terminal using the
  // operator's existing login password (e.g. after a reinstall wiped secure
  // storage). Stores the fresh session on success. Returns null on success, or
  // the error message to show the operator.
  Future<String?> recover(String serial, String password) async {
    final res = await getIt<IUserFacade>().recover(
      payload: {'serial_number': serial, 'password': password},
    );

    String? error;
    Map<String, dynamic>? data;
    res.fold(
      (ServerFailure failure) => failure.map(
        serverError: (e) => error = e.message,
        apiFailure: (e) => error = e.message ?? 'Could not restore terminal',
      ),
      (env) => data = (env['data'] ?? env) as Map<String, dynamic>,
    );
    if (data == null) return error ?? 'Could not restore terminal';

    await storeSession(data!, serial);
    return null;
  }

  // Post-authentication bootstrap: pull RKI keys and open the realtime channel.
  Future<void> onAuthenticated(WidgetRef ref) async {
    try {
      await keyDownload(ref, background: true);
    } catch (e) {
      log('Key download failed post-auth: $e');
    }
    Future.delayed(const Duration(milliseconds: 50), () => webToken(ref));
  }

  void onFirstName(String value) {
    state = state.copyWith(
      firstName: value,
    );
  }

  void onTid(String value) {
    state = state.copyWith(
      tid: value,
    );
  }

  void onMid(String value) {
    state = state.copyWith(
      mid: value,
    );
  }

  void onPhone(String value) {
    state = state.copyWith(
      phone: value,
    );
  }

  void onSerial(String value) {
    state = state.copyWith(
      serial: value,
    );
  }

  void onEmail(String value) {
    state = state.copyWith(
      email: value,
    );
  }

  void onAvatar(String value) {
    state = state.copyWith(
      avatar: value,
    );
  }

  void onName(String value) {
    state = state.copyWith(
      name: value,
    );
  }

  void onOtherNames(String value) {
    state = state.copyWith(
      otherNames: value
    );
  }

  void onAddress(String value) {
    state = state.copyWith(
      address: value,
    );
  }

  void onAccountNumber(String value) {
    state = state.copyWith(
      accountNumber: value,
    );
  }

  void onBalance(double value) {
    state = state.copyWith(
      balance: value,
    );
  }

  void onBank(String value) {
    state = state.copyWith(
      bank: value,
    );
  }

  void onPinScreen(String value) {
    state = state.copyWith(
      pinScreen: value,
    );
  }

  bool checkLogin() {
    final settingBox = objectBox.store.box<Setting>();

    Setting? setting = settingBox.get(1);
    log('setting:: $setting');

    if( setting != null ) {
      setUser();
      state = state.copyWith(isLoggedIn: setting.auth);

      return true;
    }

    return false;
  }

  setAuth( bool value ) {
    final settingBox = objectBox.store.box<Setting>();
    Setting? setting = settingBox.get(1);

    if ( setting == null ) {
      setting = Setting(auth: value, id: 1);
    }
    else {
      setting = setting.copyWith(auth: value);
    }

    int rt = settingBox.put(setting);
    log('setAuth put: $rt');

    state = state.copyWith(isLoggedIn: value);
  }

  Future logout() async {
    final userBox = objectBox.store.box<UserModel>();
    final settingsBox = objectBox.store.box<Setting>();
    userBox.removeAll();
    settingsBox.removeAll();

    // Clear the device session tokens. The device_secret is kept so the
    // terminal can silently re-authenticate from the activation screen without
    // a fresh admin-issued code; clearing the activated flag is unnecessary.
    const storage = FlutterSecureStorage();
    final io = AppUtil.getIOSOptions();
    final ao = AppUtil.getAndroidOptions();
    await storage.delete(key: Prefs.accessToken, iOptions: io, aOptions: ao);
    await storage.delete(key: Prefs.refreshToken, iOptions: io, aOptions: ao);
    Prefs.setString(Prefs.accessToken, '');
    // End the operator session so the next boot shows the login gate again.
    Prefs.setInt(Prefs.loginAt, 0);

    state = state.copyWith(isLoggedIn: false);
  }

  // Refresh terminal identity + wallet balance from the device API.
  refreshDashboard() {
    getIt<IUserFacade>().me().then((response) {
      response.fold((failure) {}, (success) {
        onTerminal((success['data'] ?? success) as Map<String, dynamic>);
      });
    });
    getIt<IUserFacade>().balance().then((response) {
      response.fold((failure) {}, (success) {
        applyBalance((success['data'] ?? success) as Map<String, dynamic>);
      });
    });
  }


  Future<void> keyDownload(WidgetRef ref, {background = false}) async
  {
    log("Starting key download process (background: $background)");

    if ( !background ) {
      ref.read(loadingProvider.notifier).show(ref.context, 'Key Download, Please wait...');
    }

    try {
      // The terminal is resolved from the device token; no serial needed.
      // processor omitted → backend routing resolves the active processor.
      await getIt<IUserFacade>().keyDownload().then((response) {
        response.fold((failure) {
            log("Key download failed: $failure");
            if (!background) {
              failure.map(serverError: (e) {
                    AppDialog.showToast(ref.context, ToastificationType.error, e.message);
                  },
                  apiFailure: (e) {
                    AppDialog.showToast(ref.context, ToastificationType.error, e.message!);
                  }
                );
            }
            }, (success) async {
            log("Key download API response: $success");
              if ( success['success'] == true ) {
                log("Key download successful, saving keys to device...");

                // save keys
                await setKeys(success['data']);

                Future.delayed(const Duration(milliseconds: 100), () async => await methodChannel.invokeMethod('prep-device'));
                log("Device preparation completed");
              } else {
                log("Key download API returned success=false");
              }
        });
      });
    } catch (e) {
      log("Exception during key download: $e");
      if (!background) {
        AppDialog.showToast(ref.context, ToastificationType.error, 'Key download failed: $e');
      }
      rethrow; // Re-throw to allow caller to handle the error
    }

    if ( !background ) {
      ref.read(loadingProvider.notifier).hide(ref.context);
    }

    log("Key download process completed");
  }

  Future<void> setKeys( Map data ) async {
    log("Setting keys to device storage...");

    // The cashbridgepay RKI response (GET /v1/business/pos/keys) returns each
    // key and its KCV as separate fields — TMK/TSK/TPK transport-enciphered
    // under the firmware comKey — unlike the legacy response that concatenated
    // key+KCV into one 38-char string.
    var prefs = await SharedPreferences.getInstance();
    await prefs.setString('device', ENV.device);
    await prefs.setString('tid', '${data['tid'] ?? ''}');
    await prefs.setString('mid', '${data['mid'] ?? ''}');
    await prefs.setString('tmk', '${data['tmk'] ?? ''}');
    await prefs.setString('tmk_kcv', '${data['tmk_kcv'] ?? ''}');
    await prefs.setString('tpk', '${data['tpk'] ?? ''}');
    await prefs.setString('tpk_kcv', '${data['tpk_kcv'] ?? ''}');
    await prefs.setString('tsk', '${data['tsk'] ?? ''}');
    await prefs.setString('tsk_kcv', '${data['tsk_kcv'] ?? ''}');
    // EMV terminal config (country/currency/MCC/address) is not part of RKI;
    // default to Nigeria (ISO 566) until a config endpoint provides it.
    await prefs.setString('country_code', '${data['country_code'] ?? '566'}');
    await prefs.setString('currency_code', '${data['currency_code'] ?? '566'}');
    await prefs.setString('merchant_address', '${data['name_location'] ?? ''}');
    await prefs.setString('mcc', '${data['mcc'] ?? '6011'}');

    log("Keys successfully saved to device storage");
  }


  Future<void> webToken(WidgetRef ref) async
  {
    await getIt<IUserFacade>().webToken().then((response) {
      response.fold((failure) {
        failure.map(serverError: (e) {
          AppDialog.showToast(ref.context, ToastificationType.error, e.message);
        },
            apiFailure: (e) {
              AppDialog.showToast(ref.context, ToastificationType.error, e.message!);
            }
        );
      }, (res) async {
        log("success: $res");
        if ( res['success'] ) {

          // activate websocket with token
          print('TOKEN:: ${res['data']['token']}');
          print('SERIAL:: ${state.serial}');

          WebSocketService.instance.onInflowTransaction = (transaction) {
            final context = AppUtil.navigatorKey.currentContext;
            if (context != null) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => TransactionDetail(transaction: transaction),
                ),
              ).then((_) async {
                await UserProvider.methodChannel.invokeMethod('print-transaction', {
                  "channel": "inflow_${state.serial}",
                  ...transaction.toJson(),
                });
              });
            } else {
              print("Navigator context is null. Could not push transaction detail screen.");
            }
          };

          // Owner remote-management commands on control_{serial}. The backend
          // enforces status/feature server-side on every request, so here we
          // only need to react to the credential/lifecycle commands: forcing the
          // operator back through auth applies the server-side block or the
          // cleared password/PIN (the device then re-onboards). feature_update /
          // config_refresh need no forced action — the menu refreshes on the
          // next dashboard load and the server gate already blocks disabled
          // services.
          WebSocketService.instance.onControlCommand = (command, _) async {
            switch (command) {
              case 'block':
              case 'logout':
              case 'pin_reset':
              case 'password_reset':
                WebSocketService.instance.disconnect();
                await logout();
                break;
              case 'request_location':
                // Owner tapped "refresh location" in the business app. Get a
                // fresh GPS fix from the device and report it back; the backend
                // stores it as the terminal's last location and the business app
                // reverse-geocodes it to an address.
                await _reportCurrentLocation();
                break;
              case 'unblock':
              case 'feature_update':
              case 'config_refresh':
                break;
            }
          };

          // The device API returns the channels + Centrifugo url to use;
          // fall back to the per-serial channel names if absent.
          final data = (res['data'] ?? const {}) as Map;
          final channels = ((data['channels'] as List?)?.map((e) => e.toString()).toList()) ??
              ["print_${state.serial}", "inflow_${state.serial}"];
          // Per-channel subscription tokens (bind each subscription to this
          // device so it can't subscribe to another tenant's channels). Absent
          // on older backends — the websocket service then subscribes tokenless.
          final tokens = <String, String>{};
          final rawTokens = data['tokens'];
          if (rawTokens is Map) {
            rawTokens.forEach((k, v) => tokens[k.toString()] = v.toString());
          }
          WebSocketService.instance.connect(
            data['token'],
            channels,
            state,
            url: data['url']?.toString(),
            tokens: tokens,
          );
        }
      });
    });
  }

  /// Answers an owner's request_location control command: asks the native layer
  /// for a fresh GPS fix and reports it to the backend (POST /pos/location),
  /// which stores it as this terminal's last-known location. Best-effort —
  /// reports null coordinates when no fix is available so the app stops waiting,
  /// and swallows errors (this is advisory location, never gates anything).
  Future<void> _reportCurrentLocation() async {
    try {
      final fix = await methodChannel.invokeMethod('get-location');
      final payload = <String, dynamic>{
        'latitude': fix is Map ? fix['latitude'] : null,
        'longitude': fix is Map ? fix['longitude'] : null,
        'accuracy': fix is Map ? fix['locationAccuracy'] : null,
      };
      await getIt<IUserFacade>().reportLocation(payload: payload);
      log('reported device location: $payload');
    } catch (e) {
      log('reportLocation failed: $e');
    }
  }
}
