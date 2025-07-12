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
  Future<Response<Map<String, dynamic>>> register(Map<String, dynamic> data) {
    final Uri $url = Uri.parse('https://api.kashpay.ng/v1/register');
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
  Future<Response<Map<String, dynamic>>> verify(Map<String, dynamic> data) {
    final Uri $url = Uri.parse('https://api.kashpay.ng/v1/verify');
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
  Future<Response<UserModel>> login(Map<String, dynamic> data) {
    final Uri $url = Uri.parse('https://api.kashpay.ng/v1/auth');
    final $body = data;
    final Request $request = Request(
      'POST',
      $url,
      client.baseUrl,
      body: $body,
    );
    return client.send<UserModel, UserModel>($request);
  }

  @override
  Future<Response<Map<dynamic, dynamic>>> requestOtp(String phone) {
    final Uri $url =
        Uri.parse('https://api.kashpay.ng/v1/request-otp/${phone}');
    final Request $request = Request(
      'GET',
      $url,
      client.baseUrl,
    );
    return client.send<Map<dynamic, dynamic>, Map<dynamic, dynamic>>($request);
  }

  @override
  Future<Response<Map<dynamic, dynamic>>> resetAccount(
      Map<String, dynamic> payload) {
    final Uri $url = Uri.parse('https://api.kashpay.ng/v1/reset-password');
    final $body = payload;
    final Request $request = Request(
      'POST',
      $url,
      client.baseUrl,
      body: $body,
    );
    return client.send<Map<dynamic, dynamic>, Map<dynamic, dynamic>>($request);
  }

  @override
  Future<Response<Map<dynamic, dynamic>>> resetPin(
      Map<String, dynamic> payload) {
    final Uri $url = Uri.parse('https://api.kashpay.ng/v1/pin-reset');
    final $body = payload;
    final Request $request = Request(
      'POST',
      $url,
      client.baseUrl,
      body: $body,
    );
    return client.send<Map<dynamic, dynamic>, Map<dynamic, dynamic>>($request);
  }

  @override
  Future<Response<UserModel>> dashboard(String serial) {
    final Uri $url =
        Uri.parse('https://api.kashpay.ng/v1/dashboard?channel=POS');
    final Map<String, dynamic> $params = <String, dynamic>{'serial': serial};
    final Request $request = Request(
      'GET',
      $url,
      client.baseUrl,
      parameters: $params,
    );
    return client.send<UserModel, UserModel>($request);
  }

  @override
  Future<Response<List<ServiceModel>>> services(String deviceId) {
    final Uri $url = Uri.parse('https://api.kashpay.ng/v1/terminal/menu');
    final Map<String, String> $headers = {
      'deviceId': deviceId,
    };
    final Request $request = Request(
      'GET',
      $url,
      client.baseUrl,
      headers: $headers,
    );
    return client.send<List<ServiceModel>, ServiceModel>($request);
  }

  @override
  Future<Response<ActivityModel>> wallet(Map<String, String> queries) {
    final Uri $url = Uri.parse('https://api.kashpay.ng/v1/wallet/stats');
    final Map<String, dynamic> $params = queries;
    final Request $request = Request(
      'GET',
      $url,
      client.baseUrl,
      parameters: $params,
    );
    return client.send<ActivityModel, ActivityModel>($request);
  }

  @override
  Future<Response<List<WalletTransactionModel>>> walletHistory(
      Map<String, String> queries) {
    final Uri $url = Uri.parse('https://api.kashpay.ng/v1/wallet/transactions');
    final Map<String, dynamic> $params = queries;
    final Request $request = Request(
      'GET',
      $url,
      client.baseUrl,
      parameters: $params,
    );
    return client
        .send<List<WalletTransactionModel>, WalletTransactionModel>($request);
  }

  @override
  Future<Response<List<TransactionModel>>> history(
      Map<String, String> queries) {
    final Uri $url = Uri.parse('https://api.kashpay.ng/v1/transactions');
    final Map<String, dynamic> $params = queries;
    final Request $request = Request(
      'GET',
      $url,
      client.baseUrl,
      parameters: $params,
    );
    return client.send<List<TransactionModel>, TransactionModel>($request);
  }

  @override
  Future<Response<Map<String, dynamic>>> update(Map<String, dynamic> payload) {
    final Uri $url = Uri.parse('https://api.kashpay.ng/v1/profile');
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
  Future<Response<Map<String, dynamic>>> updateAvatar(
      Map<String, dynamic> file) {
    final Uri $url =
        Uri.parse('https://api.kashpay.ng/v1/profile/photo-upload');
    final $body = file;
    final Request $request = Request(
      'POST',
      $url,
      client.baseUrl,
      body: $body,
    );
    return client.send<Map<String, dynamic>, Map<String, dynamic>>($request);
  }

  @override
  Future<Response<Map<String, dynamic>>> changePassword(
      Map<String, dynamic> payload) {
    final Uri $url =
        Uri.parse('https://api.kashpay.ng/v1/user/change-password');
    final $body = payload;
    final Request $request = Request(
      'PATCH',
      $url,
      client.baseUrl,
      body: $body,
    );
    return client.send<Map<String, dynamic>, Map<String, dynamic>>($request);
  }

  @override
  Future<Response<Map<String, dynamic>>> changePin(
    Map<String, dynamic> payload,
    String route,
  ) {
    final Uri $url = Uri.parse('https://api.kashpay.ng/v1/${route}');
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
  Future<Response<Map<String, dynamic>>> updateFcmToken(
      Map<String, dynamic> payload) {
    final Uri $url = Uri.parse('https://api.kashpay.ng/v1/user/fcm-token');
    final $body = payload;
    final Request $request = Request(
      'PATCH',
      $url,
      client.baseUrl,
      body: $body,
    );
    return client.send<Map<String, dynamic>, Map<String, dynamic>>($request);
  }

  @override
  Future<Response<List<KycDto>>> kyc() {
    final Uri $url = Uri.parse('https://api.kashpay.ng/v1/kyc/all');
    final Request $request = Request(
      'GET',
      $url,
      client.baseUrl,
    );
    return client.send<List<KycDto>, KycDto>($request);
  }

  @override
  Future<Response<Map<String, dynamic>>> kycUpgrade(
      Map<String, dynamic> payload) {
    final Uri $url = Uri.parse('https://api.kashpay.ng/v1/kyc/upgrade');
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
  Future<Response<Map<String, dynamic>>> userUpgrade(
      Map<String, dynamic> data) {
    final Uri $url = Uri.parse('https://api.kashpay.ng/v1/user/upgrade');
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
  Future<Response<Map<String, dynamic>>> keyDownload(String serial) {
    final Uri $url =
        Uri.parse('https://api.kashpay.ng/v1/key-download/${serial}');
    final Request $request = Request(
      'GET',
      $url,
      client.baseUrl,
    );
    return client.send<Map<String, dynamic>, Map<String, dynamic>>($request);
  }

  @override
  Future<Response<Map<String, dynamic>>> cashOut(Map<String, dynamic> data) {
    final Uri $url =
        Uri.parse('https://api.kashpay.ng/v1/services/card/purchase');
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
  Future<Response<Map<String, dynamic>>> appUpdate(Map<String, dynamic> data) {
    final Uri $url = Uri.parse('https://api.kashpay.ng/v1/app-update/check');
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
  Future<Response<Map<String, dynamic>>> download(Map<String, dynamic> data) {
    final Uri $url = Uri.parse('https://api.kashpay.ng/v1/app-update/download');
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
  Future<Response<TransactionModel>> requeryTransaction(String reference) {
    final Uri $url = Uri.parse(
        'https://api.kashpay.ng/v1/transactions/${reference}/requery');
    final Request $request = Request(
      'POST',
      $url,
      client.baseUrl,
    );
    return client.send<TransactionModel, TransactionModel>($request);
  }

  @override
  Future<Response<Map<String, dynamic>>> webToken() {
    final Uri $url = Uri.parse('https://api.kashpay.ng/v1/ws-token');
    final Request $request = Request(
      'GET',
      $url,
      client.baseUrl,
    );
    return client.send<Map<String, dynamic>, Map<String, dynamic>>($request);
  }
}
