import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kashpay_pos/app/prefs.dart';
import 'package:recase/recase.dart';

import '../contract/i_user_facade.dart';
import '../di/service_locator.dart';
import '../env.dart';


final appUpdateProvider = StateNotifierProvider<AppUpdateNotifier, bool>((ref) {
  return AppUpdateNotifier();
});

class AppUpdateNotifier extends StateNotifier<bool> {
  Timer? _updateTimer;
  String? version = Prefs.getString(Prefs.version);

  AppUpdateNotifier() : super(false) {
    _startHourlyUpdateCheck();
  }

  void _startHourlyUpdateCheck() {
    _executeUpdateCheck(); // Immediate check at startup

    _updateTimer?.cancel(); // Cancel any existing timer
    _updateTimer = Timer.periodic(const Duration(minutes: 10), (timer) {
      _executeUpdateCheck();
    });
  }

  Future<void> _executeUpdateCheck() async {

    try {
      var payload = {
        'version': version,
        'device': ENV.device.snakeCase.toUpperCase()
      };

      await getIt<IUserFacade>().appUpdate(payload: payload).then((response) {
        response.fold((failure) {}, (data) async {

          if (data['success']) {
            int count = Prefs.getInt(Prefs.updateCount) ?? 0;
            count = data['data']['force'] ? ENV.autoUpdateCount : ++count;
            Prefs.setInt(Prefs.updateCount, count);
          }
        });
      });

    } catch (e) {
      print('Error checking for app updates: $e');
    }
  }

  @override
  void dispose() {
    _updateTimer?.cancel();
    super.dispose();
  }
}
