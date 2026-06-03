// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payment_api_service.dart';

// **************************************************************************
// ChopperGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: type=lint
final class _$PaymentApiService extends PaymentApiService {
  _$PaymentApiService([ChopperClient? client]) {
    if (client == null) return;
    this.client = client;
  }

  @override
  final Type definitionType = PaymentApiService;

  @override
  Future<Response<Map<String, dynamic>>> dataPlans(String network) {
    final Uri $url = Uri.parse(
        'https://api.cashbridgepay.com/v1/business/pos/bills/data-plans');
    final Map<String, dynamic> $params = <String, dynamic>{'network': network};
    final Request $request = Request(
      'GET',
      $url,
      client.baseUrl,
      parameters: $params,
    );
    return client.send<Map<String, dynamic>, Map<String, dynamic>>($request);
  }

  @override
  Future<Response<Map<String, dynamic>>> bettingProviders() {
    final Uri $url = Uri.parse(
        'https://api.cashbridgepay.com/v1/business/pos/bills/betting/providers');
    final Request $request = Request(
      'GET',
      $url,
      client.baseUrl,
    );
    return client.send<Map<String, dynamic>, Map<String, dynamic>>($request);
  }

  @override
  Future<Response<Map<String, dynamic>>> electricityDiscos() {
    final Uri $url = Uri.parse(
        'https://api.cashbridgepay.com/v1/business/pos/bills/electricity/discos');
    final Request $request = Request(
      'GET',
      $url,
      client.baseUrl,
    );
    return client.send<Map<String, dynamic>, Map<String, dynamic>>($request);
  }

  @override
  Future<Response<Map<String, dynamic>>> tvProviders() {
    final Uri $url = Uri.parse(
        'https://api.cashbridgepay.com/v1/business/pos/bills/tv/providers');
    final Request $request = Request(
      'GET',
      $url,
      client.baseUrl,
    );
    return client.send<Map<String, dynamic>, Map<String, dynamic>>($request);
  }

  @override
  Future<Response<Map<String, dynamic>>> tvBouquets(String serviceId) {
    final Uri $url = Uri.parse(
        'https://api.cashbridgepay.com/v1/business/pos/bills/tv/bouquets');
    final Map<String, dynamic> $params = <String, dynamic>{
      'service_id': serviceId
    };
    final Request $request = Request(
      'GET',
      $url,
      client.baseUrl,
      parameters: $params,
    );
    return client.send<Map<String, dynamic>, Map<String, dynamic>>($request);
  }

  @override
  Future<Response<Map<String, dynamic>>> validateMeter(
      Map<String, dynamic> payload) {
    final Uri $url = Uri.parse(
        'https://api.cashbridgepay.com/v1/business/pos/bills/validate/meter');
    final $body = payload;
    final Request $request = Request(
      'POST',
      $url,
      client.baseUrl,
      body: $body,
    );
    return client.send<Map<String, dynamic>, Map<String, dynamic>>($request);
  }

  @override
  Future<Response<Map<String, dynamic>>> validateSmartCard(
      Map<String, dynamic> payload) {
    final Uri $url = Uri.parse(
        'https://api.cashbridgepay.com/v1/business/pos/bills/validate/smart-card');
    final $body = payload;
    final Request $request = Request(
      'POST',
      $url,
      client.baseUrl,
      body: $body,
    );
    return client.send<Map<String, dynamic>, Map<String, dynamic>>($request);
  }

  @override
  Future<Response<Map<String, dynamic>>> validateBetting(
      Map<String, dynamic> payload) {
    final Uri $url = Uri.parse(
        'https://api.cashbridgepay.com/v1/business/pos/bills/validate/betting');
    final $body = payload;
    final Request $request = Request(
      'POST',
      $url,
      client.baseUrl,
      body: $body,
    );
    return client.send<Map<String, dynamic>, Map<String, dynamic>>($request);
  }

  @override
  Future<Response<Map<String, dynamic>>> purchaseAirtime(
      Map<String, dynamic> payload) {
    final Uri $url = Uri.parse(
        'https://api.cashbridgepay.com/v1/business/pos/bills/airtime');
    final $body = payload;
    final Request $request = Request(
      'POST',
      $url,
      client.baseUrl,
      body: $body,
    );
    return client.send<Map<String, dynamic>, Map<String, dynamic>>($request);
  }

  @override
  Future<Response<Map<String, dynamic>>> purchaseData(
      Map<String, dynamic> payload) {
    final Uri $url =
        Uri.parse('https://api.cashbridgepay.com/v1/business/pos/bills/data');
    final $body = payload;
    final Request $request = Request(
      'POST',
      $url,
      client.baseUrl,
      body: $body,
    );
    return client.send<Map<String, dynamic>, Map<String, dynamic>>($request);
  }

  @override
  Future<Response<Map<String, dynamic>>> purchaseElectricity(
      Map<String, dynamic> payload) {
    final Uri $url = Uri.parse(
        'https://api.cashbridgepay.com/v1/business/pos/bills/electricity');
    final $body = payload;
    final Request $request = Request(
      'POST',
      $url,
      client.baseUrl,
      body: $body,
    );
    return client.send<Map<String, dynamic>, Map<String, dynamic>>($request);
  }

  @override
  Future<Response<Map<String, dynamic>>> purchaseCable(
      Map<String, dynamic> payload) {
    final Uri $url =
        Uri.parse('https://api.cashbridgepay.com/v1/business/pos/bills/cable');
    final $body = payload;
    final Request $request = Request(
      'POST',
      $url,
      client.baseUrl,
      body: $body,
    );
    return client.send<Map<String, dynamic>, Map<String, dynamic>>($request);
  }

  @override
  Future<Response<Map<String, dynamic>>> fundBetting(
      Map<String, dynamic> payload) {
    final Uri $url = Uri.parse(
        'https://api.cashbridgepay.com/v1/business/pos/bills/betting');
    final $body = payload;
    final Request $request = Request(
      'POST',
      $url,
      client.baseUrl,
      body: $body,
    );
    return client.send<Map<String, dynamic>, Map<String, dynamic>>($request);
  }

  @override
  Future<Response<Map<String, dynamic>>> banks() {
    final Uri $url = Uri.parse(
        'https://api.cashbridgepay.com/v1/business/pos/transfer/banks');
    final Request $request = Request(
      'GET',
      $url,
      client.baseUrl,
    );
    return client.send<Map<String, dynamic>, Map<String, dynamic>>($request);
  }

  @override
  Future<Response<Map<String, dynamic>>> transferBeneficiaries() {
    final Uri $url = Uri.parse(
        'https://api.cashbridgepay.com/v1/business/pos/transfer/beneficiaries');
    final Request $request = Request(
      'GET',
      $url,
      client.baseUrl,
    );
    return client.send<Map<String, dynamic>, Map<String, dynamic>>($request);
  }

  @override
  Future<Response<Map<String, dynamic>>> nameEnquiry(
      Map<String, dynamic> payload) {
    final Uri $url = Uri.parse(
        'https://api.cashbridgepay.com/v1/business/pos/transfer/name-enquiry');
    final $body = payload;
    final Request $request = Request(
      'POST',
      $url,
      client.baseUrl,
      body: $body,
    );
    return client.send<Map<String, dynamic>, Map<String, dynamic>>($request);
  }

  @override
  Future<Response<Map<String, dynamic>>> initiateTransfer(
      Map<String, dynamic> payload) {
    final Uri $url =
        Uri.parse('https://api.cashbridgepay.com/v1/business/pos/transfer');
    final $body = payload;
    final Request $request = Request(
      'POST',
      $url,
      client.baseUrl,
      body: $body,
    );
    return client.send<Map<String, dynamic>, Map<String, dynamic>>($request);
  }
}
