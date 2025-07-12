import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:kashpay_pos/app/http/api/client/payment/payment_api_service.dart';
import 'package:kashpay_pos/app/http/api/client/user/user_api_service.dart';
import 'package:kashpay_pos/app/http/api/client/monitoring/monitoring_api_service.dart';
import 'package:kashpay_pos/app/prefs.dart';
import 'package:kashpay_pos/app/di/service_locator.config.dart';

final GetIt getIt = GetIt.instance;

@injectableInit
void configureInjection(String env) {
  getIt.init();
  getIt.registerSingletonAsync<SharedPreferences>(() async => await Prefs.load());
  getIt.registerFactory<UserApiService>(() => UserApiService.create());
  getIt.registerFactory<PaymentApiService>(() => PaymentApiService.create());
  getIt.registerFactory<MonitoringApiService>(() => MonitoringApiService.create());
}
