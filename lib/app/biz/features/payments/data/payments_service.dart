import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:kashpay_pos/app/biz/core/network/dio_provider.dart';

/// Thin HTTP layer over the `/bills/*` and `/transfer/*`
/// backend endpoints. The dio interceptor pipeline auto-injects `X-Business-ID`,
/// `Authorization`, and the four-layer security headers, so service methods
/// stay free of header plumbing.
class PaymentsService {
  final Dio _dio;
  PaymentsService(this._dio);

  // ─── Bills ───

  Future<List<Map<String, dynamic>>> getDataPlans(String network) async {
    final res = await _dio.get(
      '/bills/data-plans',
      queryParameters: {'network': network},
    );
    final data = res.data;
    if (data is Map && data['plans'] is List) {
      return (data['plans'] as List).cast<Map<String, dynamic>>();
    }
    if (data is List) return data.cast<Map<String, dynamic>>();
    return const [];
  }

  Future<List<String>> getBettingProviders() async {
    final res = await _dio.get('/bills/betting/providers');
    final data = res.data;
    if (data is List) return data.cast<String>();
    return const [];
  }

  Future<Map<String, dynamic>> validateMeter({
    required String disco,
    required String meterNumber,
    required String meterType,
  }) async {
    final res = await _dio.post(
      '/bills/validate/meter',
      data: {
        'disco': disco,
        'meter_number': meterNumber,
        'meter_type': meterType,
      },
    );
    return Map<String, dynamic>.from(res.data as Map);
  }

  Future<Map<String, dynamic>> validateSmartCard({
    required String provider,
    required String smartCardNo,
  }) async {
    final res = await _dio.post(
      '/bills/validate/smart-card',
      data: {'provider': provider, 'smart_card_no': smartCardNo},
    );
    return Map<String, dynamic>.from(res.data as Map);
  }

  Future<Map<String, dynamic>> validateBetting({
    required String provider,
    required String customerId,
  }) async {
    final res = await _dio.post(
      '/bills/validate/betting',
      data: {'provider': provider, 'customer_id': customerId},
    );
    return Map<String, dynamic>.from(res.data as Map);
  }

  Future<Map<String, dynamic>> purchaseAirtime({
    required String network,
    required String phone,
    required double amount,
  }) async {
    final res = await _dio.post(
      '/bills/airtime',
      data: {'network': network, 'phone': phone, 'amount': amount},
    );
    return Map<String, dynamic>.from(res.data as Map);
  }

  Future<Map<String, dynamic>> purchaseData({
    required String network,
    required String phone,
    required String planCode,
    required double amount,
  }) async {
    final res = await _dio.post(
      '/bills/data',
      data: {
        'network': network,
        'phone': phone,
        'plan_code': planCode,
        'amount': amount,
      },
    );
    return Map<String, dynamic>.from(res.data as Map);
  }

  Future<Map<String, dynamic>> purchaseElectricity({
    required String disco,
    required String meterNumber,
    required String meterType,
    required double amount,
  }) async {
    final res = await _dio.post(
      '/bills/electricity',
      data: {
        'disco': disco,
        'meter_number': meterNumber,
        'meter_type': meterType,
        'amount': amount,
      },
    );
    return Map<String, dynamic>.from(res.data as Map);
  }

  Future<Map<String, dynamic>> purchaseCableTv({
    required String provider,
    required String smartCardNo,
    required String bouquetCode,
    required double amount,
  }) async {
    final res = await _dio.post(
      '/bills/cable',
      data: {
        'provider': provider,
        'smart_card_no': smartCardNo,
        'bouquet_code': bouquetCode,
        'amount': amount,
      },
    );
    return Map<String, dynamic>.from(res.data as Map);
  }

  Future<Map<String, dynamic>> fundBetting({
    required String provider,
    required String customerId,
    required double amount,
  }) async {
    final res = await _dio.post(
      '/bills/betting',
      data: {
        'provider': provider,
        'customer_id': customerId,
        'amount': amount,
      },
    );
    return Map<String, dynamic>.from(res.data as Map);
  }

  // ─── Transfers ───

  Future<List<Map<String, dynamic>>> getBanks() async {
    final res = await _dio.get('/transfer/banks');
    final data = res.data;
    if (data is List) return data.cast<Map<String, dynamic>>();
    return const [];
  }

  Future<Map<String, dynamic>> nameEnquiry({
    required String accountNumber,
    required String bankCode,
  }) async {
    final res = await _dio.post(
      '/transfer/name-enquiry',
      data: {'account_number': accountNumber, 'bank_code': bankCode},
    );
    return Map<String, dynamic>.from(res.data as Map);
  }

  Future<Map<String, dynamic>> singleTransfer({
    required String accountNumber,
    required String bankCode,
    required String amount,
    String? narration,
  }) async {
    final res = await _dio.post(
      '/transfer',
      data: {
        'account_number': accountNumber,
        'bank_code': bankCode,
        'amount': amount,
        if (narration != null) 'narration': narration,
      },
    );
    return Map<String, dynamic>.from(res.data as Map);
  }

  Future<Map<String, dynamic>> bulkTransfer({
    required List<Map<String, dynamic>> transfers,
    String? narration,
  }) async {
    final res = await _dio.post(
      '/transfer/bulk',
      data: {
        'transfers': transfers,
        if (narration != null) 'narration': narration,
      },
    );
    return Map<String, dynamic>.from(res.data as Map);
  }

  Future<Map<String, dynamic>> lookupUsername(String username) async {
    final res = await _dio.post(
      '/transfer/username/lookup',
      data: {'username': username},
    );
    return Map<String, dynamic>.from(res.data as Map);
  }

  Future<Map<String, dynamic>> sendToUsername({
    required String username,
    required String amount,
    required String transactionPin,
    String? narration,
  }) async {
    final res = await _dio.post(
      '/transfer/username',
      data: {
        'username': username,
        'amount': amount,
        'transaction_pin': transactionPin,
        if (narration != null) 'narration': narration,
      },
    );
    return Map<String, dynamic>.from(res.data as Map);
  }
}

/// Riverpod provider — single instance per dio.
final paymentsServiceProvider = Provider<PaymentsService>((ref) {
  final dio = ref.watch(dioProvider);
  return PaymentsService(dio);
});
