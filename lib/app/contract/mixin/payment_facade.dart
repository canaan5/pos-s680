import 'package:chopper/chopper.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:kashpay_pos/app/contract/core/failures.dart';
import 'package:kashpay_pos/app/contract/i_payment_facade.dart';
import 'package:kashpay_pos/app/di/service_locator.dart';
import 'package:kashpay_pos/app/http/api/client/payment/payment_api_service.dart';
import 'package:kashpay_pos/app/http/api/exceptions/api_exception.dart';
import 'package:kashpay_pos/app/model/api-response.dart';


// Translates the firmware's legacy VAS facade calls onto the cashbridgepay
// device API (/v1/business/pos/bills/* + /transfer/*). The six VAS screens were
// written against the old kashpay aggregate response shapes
// ({data:{fees,beneficiaries,providers}}, {data:{plans}}, {data:{banks,beneficiaries}},
// validate→{data:{account_name,charge}}); this layer composes the new endpoints
// and re-emits those exact shapes so the screens render unchanged. The screens
// read `body['success']` + `body['data'][...]`, so every method returns the
// full {success, data} envelope.
@LazySingleton(as: IPaymentFacade)
class PaymentFacade with HttpHandlerMixin implements IPaymentFacade {

  // Airtime/data networks. The device API has no providers lookup — networks are
  // backend slugs. `id` is the slug sent to the API; `name` drives the display +
  // logo asset (assets/images/bills/{name.toLowerCase()}.webp).
  static const List<Map<String, String>> _networks = [
    {'id': 'mtn', 'name': 'MTN'},
    {'id': 'airtel', 'name': 'Airtel'},
    {'id': 'glo', 'name': 'Glo'},
    {'id': '9mobile', 'name': '9mobile'},
  ];

  // Business VAS has no customer-facing fee today (backend calculate-fee = ₦0).
  // A single zero-fee tier keeps the fee-driven UI safe (payment.fees[0],
  // PaymentProvider.onFeeSetup).
  static const List<Map<String, dynamic>> _zeroFees = [
    {'service': '', 'amount': 0, 'amount_type': 'FIXED', 'cap': 0, 'min_amount': 0, 'max_amount': 1000000000}
  ];

  // The device response envelope is {success, message, data}. Pull `data`,
  // tolerant of a converter that already unwrapped it.
  dynamic _data(Response result) {
    final body = result.body;
    if (body is Map && body.containsKey('data')) return body['data'];
    return body;
  }

  ServerFailure _fail(Response result) {
    final err = result.error;
    if (err is Map<String, dynamic>) {
      final r = ApiResponse.fromJson(err);
      return ServerFailure.apiFailure(success: r.success, message: r.message, data: r.data, errors: r.errors);
    }
    return ServerFailure.serverError(message: 'Request failed (${result.statusCode})');
  }

  // First non-empty value among the candidate keys — defensive against the
  // raw upstream-provider field names returned by the validate endpoints.
  String _pick(Map data, List<String> keys, {String fallback = ''}) {
    for (final k in keys) {
      final v = data[k];
      if (v != null && v.toString().isNotEmpty) return v.toString();
    }
    return fallback;
  }

  num _num(Map data, List<String> keys) {
    for (final k in keys) {
      final v = data[k];
      if (v is num) return v;
      if (v != null) {
        final p = num.tryParse(v.toString());
        if (p != null) return p;
      }
    }
    return 0;
  }

  @override
  Future<Either<ServerFailure, Map<String, dynamic>>> providers({required String service}) async {
    try {
      switch (service) {
        case 'airtime':
        case 'data':
          return right({'success': true, 'data': {'fees': _zeroFees, 'beneficiaries': [], 'providers': _networks}});

        case 'cabletv':
          final result = await getIt<PaymentApiService>().tvProviders();
          if (!result.isSuccessful) return left(_fail(result));
          final list = (_data(result) as List?) ?? [];
          final providers = list
              .map((e) => {'id': (e['code'] ?? '').toString(), 'name': (e['name'] ?? '').toString()})
              .toList();
          return right({'success': true, 'data': {'fees': _zeroFees, 'beneficiaries': [], 'providers': providers}});

        case 'betting':
          final result = await getIt<PaymentApiService>().bettingProviders();
          if (!result.isSuccessful) return left(_fail(result));
          final list = (_data(result) as List?) ?? [];
          // betting screen reads data['services']
          final services = list.map((e) => {'id': e.toString(), 'name': e.toString()}).toList();
          return right({'success': true, 'data': {'fees': _zeroFees, 'beneficiaries': [], 'services': services}});

        default:
          return right({'success': true, 'data': {'fees': _zeroFees, 'beneficiaries': [], 'providers': []}});
      }
    } catch (e) {
      return left(ServerFailure.serverError(message: 'Failed to load providers'));
    }
  }

  @override
  Future<Either<ServerFailure, Map<String, dynamic>>> packages({required String service, required String provider}) async {
    Response? result;
    try {
      if (service == 'cabletv') {
        result = await getIt<PaymentApiService>().tvBouquets(provider);
        if (!result.isSuccessful) return left(_fail(result));
        final list = (_data(result) as List?) ?? [];
        final packages = list.map((e) => {
              'name': _pick(e as Map, ['name', 'title', 'package', 'description']),
              'code': _pick(e, ['code', 'bouquet_code', 'id', 'variation_code']),
              'amount': _num(e, ['amount', 'price', 'value']).toDouble(),
              'validity': _pick(e, ['validity', 'duration', 'period']),
            }).toList();
        // cable screen reads data['packages']
        return right({'success': true, 'data': {'packages': packages}});
      }

      // internet-data
      result = await getIt<PaymentApiService>().dataPlans(provider);
      if (!result.isSuccessful) return left(_fail(result));
      final data = (_data(result) as Map?) ?? const {};
      final rawPlans = (data['plans'] as List?) ?? [];
      final plans = rawPlans.map((e) {
        final p = e as Map;
        return {
          'name': _pick(p, ['name', 'plan_name', 'title', 'package', 'description']),
          // plan_code is the identifier PurchaseData expects (upstream TariffID).
          'code': _pick(p, ['plan_code', 'code', 'id', 'tariffId', 'tariff_id', 'planId', 'variation_code', 'product_code']),
          'amount': _num(p, ['amount', 'price', 'value', 'face_value', 'variation_amount']).toDouble(),
          'validity': _pick(p, ['validity', 'duration', 'period', 'days']),
        };
      }).toList();
      return right({'success': true, 'data': {'plans': plans}});
    } catch (e) {
      return left(ServerFailure.serverError(message: catchExceptions(result, e)));
    }
  }

  @override
  Future<Either<ServerFailure, Map<String, dynamic>>> powerPackages() async {
    Response? result;
    try {
      result = await getIt<PaymentApiService>().electricityDiscos();
      if (!result.isSuccessful) return left(_fail(result));
      final data = (_data(result) as Map?) ?? const {};
      final discos = (data['discos'] as List?) ?? [];
      // PowerDto is {name, code}; discos are bare codes (IKEJA, EKO, …).
      final providers = discos.map((d) => {'name': d.toString(), 'code': d.toString()}).toList();
      return right({'success': true, 'data': {'fees': _zeroFees, 'beneficiaries': [], 'providers': providers}});
    } catch (e) {
      return left(ServerFailure.serverError(message: catchExceptions(result, e)));
    }
  }

  @override
  Future<Either<ServerFailure, Map<String, dynamic>>> validateAccount({required String service, required Map<String, dynamic> payload}) async {
    Response? result;
    try {
      switch (service) {
        case 'transfer':
          result = await getIt<PaymentApiService>().nameEnquiry({
            'account_number': payload['account_number'],
            'bank_code': payload['bank_code'],
          });
          if (!result.isSuccessful) return left(_fail(result));
          final data = (_data(result) as Map?) ?? const {};
          return right({'success': true, 'data': {
            'account_name': _pick(data, ['account_name', 'accountName']),
            'payment_data': null,
            'charge': 0, // business transfers carry no preview fee
            ...data.cast<String, dynamic>(),
          }});

        case 'electricity':
          result = await getIt<PaymentApiService>().validateMeter({
            'disco': payload['code'],
            'meter': payload['meter'],
            'vendType': (payload['type'] ?? '').toString(),
          });
          if (!result.isSuccessful) return left(_fail(result));
          final data = (_data(result) as Map?) ?? const {};
          return right({'success': true, 'data': {
            'account_name': _pick(data, ['account_name', 'accountName', 'customerName', 'customer_name', 'name']),
            'address': _pick(data, ['address', 'customerAddress', 'customer_address']),
            'charge': 0,
          }});

        case 'cabletv':
          result = await getIt<PaymentApiService>().validateSmartCard({
            'provider': payload['provider'],
            'smartCardNumber': payload['account_id'],
          });
          if (!result.isSuccessful) return left(_fail(result));
          final data = (_data(result) as Map?) ?? const {};
          return right({'success': true, 'data': {
            'account_name': _pick(data, ['account_name', 'accountName', 'customerName', 'customer_name', 'name']),
            'address': _pick(data, ['address']),
            'charge': 0,
          }});

        case 'betting':
          result = await getIt<PaymentApiService>().validateBetting({
            'provider': payload['provider'],
            'customerId': payload['recipient'],
          });
          if (!result.isSuccessful) return left(_fail(result));
          final data = (_data(result) as Map?) ?? const {};
          return right({'success': true, 'data': {
            'name': _pick(data, ['name', 'account_name', 'accountName', 'customerName', 'customer_name']),
            'address': _pick(data, ['address']),
          }});

        default:
          return left(ServerFailure.serverError(message: 'Unsupported validation: $service'));
      }
    } catch (e) {
      return left(ServerFailure.serverError(message: catchExceptions(result, e)));
    }
  }

  @override
  Future<Either<ServerFailure, Map<String, dynamic>>> bankList() async {
    try {
      final banksRes = await getIt<PaymentApiService>().banks();
      if (!banksRes.isSuccessful) return left(_fail(banksRes));
      final bankRows = (_data(banksRes) as List?) ?? [];
      final banks = bankRows
          .map((e) => {'code': (e['code'] ?? '').toString(), 'name': (e['name'] ?? '').toString()})
          .toList();

      // Saved transfer beneficiaries (best-effort — empty on failure).
      List beneficiaries = [];
      try {
        final benRes = await getIt<PaymentApiService>().transferBeneficiaries();
        if (benRes.isSuccessful) {
          final rows = (_data(benRes) as List?) ?? [];
          beneficiaries = rows
              .map((e) => {
                    'account_no': (e['account_number'] ?? '').toString(),
                    'name': (e['account_name'] ?? '').toString(),
                    'provider': (e['bank_name'] ?? '').toString(),
                    'code': (e['bank_code'] ?? '').toString(),
                  })
              .toList();
        }
      } catch (_) {/* beneficiaries are optional */}

      return right({'success': true, 'data': {'banks': banks, 'beneficiaries': beneficiaries}});
    } catch (e) {
      return left(ServerFailure.serverError(message: 'Failed to load banks'));
    }
  }

  @override
  Future<Either<ServerFailure, Map<String, dynamic>>> purchase({required String service, required Map<String, dynamic> payload}) async {
    Response? result;
    try {
      final api = getIt<PaymentApiService>();
      switch (service) {
        case 'airtime':
          result = await api.purchaseAirtime(payload);
          break;
        case 'data':
          result = await api.purchaseData(payload);
          break;
        case 'electricity':
          result = await api.purchaseElectricity(payload);
          break;
        case 'cable':
          result = await api.purchaseCable(payload);
          break;
        case 'betting':
          result = await api.fundBetting(payload);
          break;
        default:
          return left(ServerFailure.serverError(message: 'Unsupported service: $service'));
      }

      if (result.isSuccessful) {
        return right((result.body as Map<String, dynamic>?) ?? const {'success': true});
      }
      return left(_fail(result));
    } catch (e) {
      return left(ServerFailure.serverError(message: catchExceptions(result, e)));
    }
  }

  @override
  Future<Either<ServerFailure, Map<String, dynamic>>> transfer({required Map<String, dynamic> payload}) async {
    Response? result;
    try {
      result = await getIt<PaymentApiService>().initiateTransfer(payload);
      if (result.isSuccessful) {
        return right((result.body as Map<String, dynamic>?) ?? const {'success': true});
      }
      return left(_fail(result));
    } catch (e) {
      return left(ServerFailure.serverError(message: catchExceptions(result, e)));
    }
  }
}
