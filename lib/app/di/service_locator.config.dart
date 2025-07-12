// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:kashpay_pos/app/contract/i_payment_facade.dart' as _i447;
import 'package:kashpay_pos/app/contract/i_user_facade.dart' as _i616;
import 'package:kashpay_pos/app/contract/mixin/payment_facade.dart' as _i921;
import 'package:kashpay_pos/app/contract/mixin/user_facade.dart' as _i314;
import 'package:kashpay_pos/app/facade/monitoring_facade.dart' as _i778;
import 'package:kashpay_pos/app/http/api/client/monitoring/monitoring_api_service.dart'
    as _i468;

extension GetItInjectableX on _i174.GetIt {
// initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(
      this,
      environment,
      environmentFilter,
    );
    gh.lazySingleton<_i447.IPaymentFacade>(() => _i921.PaymentFacade());
    gh.lazySingleton<_i616.IUserFacade>(() => _i314.UserFacade());
    gh.lazySingleton<_i778.IMonitoringFacade>(
        () => _i778.MonitoringFacade(gh<_i468.MonitoringApiService>()));
    return this;
  }
}
