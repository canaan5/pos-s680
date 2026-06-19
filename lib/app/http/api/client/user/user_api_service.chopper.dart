// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_api_service.dart';

// **************************************************************************
// ChopperGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: type=lint
final class _$UserApiService extends UserApiService {
  _$UserApiService([ChopperClient? client]) {
    if (client == null) return;
    this.client = client;
  }

  @override
  final Type definitionType = UserApiService;

  @override
  Future<Response<Map<String, dynamic>>> activate(Map<String, dynamic> data) {
    final Uri $url =
        Uri.parse('https://api.cashbridgepay.com/v1/business/pos/activate');
    final $body = data;
    final Request $request = Request(
      'POST',
      $url,
      client.baseUrl,
      body: $body,
    );
    return client.send<Map<String, dynamic>, Map<String, dynamic>>($request);
  }

  @override
  Future<Response<Map<String, dynamic>>> auth(Map<String, dynamic> data) {
    final Uri $url =
        Uri.parse('https://api.cashbridgepay.com/v1/business/pos/auth');
    final $body = data;
    final Request $request = Request(
      'POST',
      $url,
      client.baseUrl,
      body: $body,
    );
    return client.send<Map<String, dynamic>, Map<String, dynamic>>($request);
  }

  @override
  Future<Response<Map<String, dynamic>>> refresh(Map<String, dynamic> data) {
    final Uri $url =
        Uri.parse('https://api.cashbridgepay.com/v1/business/pos/auth/refresh');
    final $body = data;
    final Request $request = Request(
      'POST',
      $url,
      client.baseUrl,
      body: $body,
    );
    return client.send<Map<String, dynamic>, Map<String, dynamic>>($request);
  }

  @override
  Future<Response<Map<String, dynamic>>> resolve(Map<String, dynamic> data) {
    final Uri $url =
        Uri.parse('https://api.cashbridgepay.com/v1/business/pos/auth/resolve');
    final $body = data;
    final Request $request = Request(
      'POST',
      $url,
      client.baseUrl,
      body: $body,
    );
    return client.send<Map<String, dynamic>, Map<String, dynamic>>($request);
  }

  @override
  Future<Response<Map<String, dynamic>>> recover(Map<String, dynamic> data) {
    final Uri $url =
        Uri.parse('https://api.cashbridgepay.com/v1/business/pos/auth/recover');
    final $body = data;
    final Request $request = Request(
      'POST',
      $url,
      client.baseUrl,
      body: $body,
    );
    return client.send<Map<String, dynamic>, Map<String, dynamic>>($request);
  }

  @override
  Future<Response<Map<String, dynamic>>> setPassword(
      Map<String, dynamic> data) {
    final Uri $url = Uri.parse(
        'https://api.cashbridgepay.com/v1/business/pos/credentials/password');
    final $body = data;
    final Request $request = Request(
      'POST',
      $url,
      client.baseUrl,
      body: $body,
    );
    return client.send<Map<String, dynamic>, Map<String, dynamic>>($request);
  }

  @override
  Future<Response<Map<String, dynamic>>> setPin(Map<String, dynamic> data) {
    final Uri $url = Uri.parse(
        'https://api.cashbridgepay.com/v1/business/pos/credentials/pin');
    final $body = data;
    final Request $request = Request(
      'POST',
      $url,
      client.baseUrl,
      body: $body,
    );
    return client.send<Map<String, dynamic>, Map<String, dynamic>>($request);
  }

  @override
  Future<Response<Map<String, dynamic>>> login(Map<String, dynamic> data) {
    final Uri $url =
        Uri.parse('https://api.cashbridgepay.com/v1/business/pos/login');
    final $body = data;
    final Request $request = Request(
      'POST',
      $url,
      client.baseUrl,
      body: $body,
    );
    return client.send<Map<String, dynamic>, Map<String, dynamic>>($request);
  }

  @override
  Future<Response<Map<String, dynamic>>> verifyPin(Map<String, dynamic> data) {
    final Uri $url = Uri.parse(
        'https://api.cashbridgepay.com/v1/business/pos/transaction-pin/verify');
    final $body = data;
    final Request $request = Request(
      'POST',
      $url,
      client.baseUrl,
      body: $body,
    );
    return client.send<Map<String, dynamic>, Map<String, dynamic>>($request);
  }

  @override
  Future<Response<Map<String, dynamic>>> me() {
    final Uri $url =
        Uri.parse('https://api.cashbridgepay.com/v1/business/pos/me');
    final Request $request = Request(
      'GET',
      $url,
      client.baseUrl,
    );
    return client.send<Map<String, dynamic>, Map<String, dynamic>>($request);
  }

  @override
  Future<Response<Map<String, dynamic>>> balance() {
    final Uri $url =
        Uri.parse('https://api.cashbridgepay.com/v1/business/pos/balance');
    final Request $request = Request(
      'GET',
      $url,
      client.baseUrl,
    );
    return client.send<Map<String, dynamic>, Map<String, dynamic>>($request);
  }

  @override
  Future<Response<List<ServiceModel>>> menu() {
    final Uri $url =
        Uri.parse('https://api.cashbridgepay.com/v1/business/pos/menu');
    final Request $request = Request(
      'GET',
      $url,
      client.baseUrl,
    );
    return client.send<List<ServiceModel>, ServiceModel>($request);
  }

  @override
  Future<Response<Map<String, dynamic>>> transactions(
      Map<String, dynamic> queries) {
    final Uri $url =
        Uri.parse('https://api.cashbridgepay.com/v1/business/pos/transactions');
    final Map<String, dynamic> $params = queries;
    final Request $request = Request(
      'GET',
      $url,
      client.baseUrl,
      parameters: $params,
    );
    return client.send<Map<String, dynamic>, Map<String, dynamic>>($request);
  }

  @override
  Future<Response<dynamic>> history(Map<String, dynamic> queries) {
    final Uri $url =
        Uri.parse('https://api.cashbridgepay.com/v1/business/pos/history');
    final Map<String, dynamic> $params = queries;
    final Request $request = Request(
      'GET',
      $url,
      client.baseUrl,
      parameters: $params,
    );
    return client.send<dynamic, dynamic>($request);
  }

  @override
  Future<Response<Map<String, dynamic>>> reportLocation(
      Map<String, dynamic> data) {
    final Uri $url =
        Uri.parse('https://api.cashbridgepay.com/v1/business/pos/location');
    final $body = data;
    final Request $request = Request(
      'POST',
      $url,
      client.baseUrl,
      body: $body,
    );
    return client.send<Map<String, dynamic>, Map<String, dynamic>>($request);
  }

  @override
  Future<Response<Map<String, dynamic>>> cashOut(Map<String, dynamic> data) {
    final Uri $url =
        Uri.parse('https://api.cashbridgepay.com/v1/business/pos/cashouts');
    final $body = data;
    final Request $request = Request(
      'POST',
      $url,
      client.baseUrl,
      body: $body,
    );
    return client.send<Map<String, dynamic>, Map<String, dynamic>>($request);
  }

  @override
  Future<Response<Map<String, dynamic>>> keyDownload(String processor) {
    final Uri $url =
        Uri.parse('https://api.cashbridgepay.com/v1/business/pos/keys');
    final Map<String, dynamic> $params = <String, dynamic>{
      'processor': processor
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
  Future<Response<Map<String, dynamic>>> appUpdate(
    String version,
    int versionCode,
    String appKey,
  ) {
    final Uri $url =
        Uri.parse('https://api.cashbridgepay.com/v1/business/pos/app-update');
    final Map<String, dynamic> $params = <String, dynamic>{
      'version': version,
      'version_code': versionCode,
      'app_key': appKey,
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
  Future<Response<Map<String, dynamic>>> webToken() {
    final Uri $url =
        Uri.parse('https://api.cashbridgepay.com/v1/business/pos/ws-token');
    final Request $request = Request(
      'GET',
      $url,
      client.baseUrl,
    );
    return client.send<Map<String, dynamic>, Map<String, dynamic>>($request);
  }
}
