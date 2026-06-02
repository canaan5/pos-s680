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
  Future<Response<Map<String, dynamic>>> providers(String service) {
    final Uri $url = Uri.parse(
        'https://api.cashbridgepay.com/v1/services/${service}/providers');
    final Request $request = Request(
      'GET',
      $url,
      client.baseUrl,
    );
    return client.send<Map<String, dynamic>, Map<String, dynamic>>($request);
  }

  @override
  Future<Response<Map<String, dynamic>>> packages(
    String service,
    String provider,
  ) {
    final Uri $url = Uri.parse(
        'https://api.cashbridgepay.com/v1/services/${service}/${provider}/plans');
    final Request $request = Request(
      'GET',
      $url,
      client.baseUrl,
    );
    return client.send<Map<String, dynamic>, Map<String, dynamic>>($request);
  }

  @override
  Future<Response<Map<String, dynamic>>> powerPackages() {
    final Uri $url = Uri.parse(
        'https://api.cashbridgepay.com/v1/services/electricity/discos');
    final Request $request = Request(
      'GET',
      $url,
      client.baseUrl,
    );
    return client.send<Map<String, dynamic>, Map<String, dynamic>>($request);
  }

  @override
  Future<Response<Map<String, dynamic>>> validateAccount(
    String service,
    Map<String, dynamic> payload,
  ) {
    final Uri $url = Uri.parse(
        'https://api.cashbridgepay.com/v1/services/${service}/validate');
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
  Future<Response<Map<String, dynamic>>> bankList() {
    final Uri $url =
        Uri.parse('https://api.cashbridgepay.com/v1/services/transfer/banks');
    final Request $request = Request(
      'GET',
      $url,
      client.baseUrl,
    );
    return client.send<Map<String, dynamic>, Map<String, dynamic>>($request);
  }

  @override
  Future<Response<Map<String, dynamic>>> purchase(
    String service,
    Map<String, dynamic> payload,
  ) {
    final Uri $url = Uri.parse(
        'https://api.cashbridgepay.com/v1/services/${service}/purchase');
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
  Future<Response<Map<String, dynamic>>> transfer(
      Map<String, dynamic> payload) {
    final Uri $url =
        Uri.parse('https://api.cashbridgepay.com/v1/services/transfer');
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
