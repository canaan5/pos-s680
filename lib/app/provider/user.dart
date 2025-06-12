import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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

  void onDashboard(UserModel value) {
    state = state.copyWith(
      accountNumber: value.wallet['account_number'],
      balance: double.parse(value.wallet['balance'].toStringAsFixed(2)),
      bank: value.wallet['bank'],
      wallet: value.wallet,
      summary: value.summary,
      transactions: value.transactions
    );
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

  void onAdminPin(String value) {
    state = state.copyWith(
      adminPin: value,
    );
  }

  void onHideBalance(bool value) {
    state = state.copyWith(
      hideBalance: value,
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

    Prefs.setString(Prefs.accessToken, '');

    state = state.copyWith(isLoggedIn: false);
  }

  refreshDashboard() {
    getIt<IUserFacade>().dashboard(serial: state.serial).then((response) {
      response.fold((failure) {}, (success) {onDashboard(success);});
    });
  }

  refreshLogin(Map<String,dynamic> payload) {
    getIt<IUserFacade>().login(payload: payload).then((response) {
      response.fold((failure) {}, (success) {saveUser(success);});
    });
  }


  Future<void> keyDownload(WidgetRef ref, {background = false}) async
  {
    log("Starting key download process (background: $background)");

    if ( !background ) {
      ref.read(loadingProvider.notifier).show(ref.context, 'Key Download, Please wait...');
    }

    try {
      var deviceSerial = await methodChannel.invokeMethod('get-serial');
      log("Device serial retrieved: $deviceSerial");

      var payload = {
        'serial': deviceSerial
      };

      await getIt<IUserFacade>().keyDownload(serial: deviceSerial).then((response) {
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

    var prefs = await SharedPreferences.getInstance();
    await prefs.setString('device', ENV.device);
    await prefs.setString('tid', data['tid']);
    await prefs.setString('mid', data['mid']);
    await prefs.setString('tmk', data['tmk'].substring(0, 32));
    await prefs.setString('tmk_kcv', data['tmk'].substring(32, 38));
    await prefs.setString('tpk', data['tpk'].substring(0, 32));
    await prefs.setString('tpk_kcv', data['tpk'].substring(32, 38));
    await prefs.setString('tsk', data['tsk'].substring(0, 32));
    await prefs.setString('tsk_kcv', data['tsk'].substring(32, 38));
    await prefs.setString('country_code', data['countryCode']);
    await prefs.setString('currency_code', data['currencyCode']);
    await prefs.setString('merchant_address', data['nameLocation']);
    await prefs.setString('mcc', data['mcc']);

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

          WebSocketService.instance.connect(res['data']['token'], ["print_${state.serial}", "inflow_${state.serial}"], state);
        }
      });
    });
  }
}
