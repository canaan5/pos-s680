// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'monitoring_api_service.dart';

// **************************************************************************
// ChopperGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: type=lint
final class _$MonitoringApiService extends MonitoringApiService {
  _$MonitoringApiService([ChopperClient? client]) {
    if (client == null) return;
    this.client = client;
  }

  @override
  final Type definitionType = MonitoringApiService;

  @override
  Future<Response<Map<String, dynamic>>> serviceMonitoring(String period) {
    final Uri $url =
        Uri.parse('https://api.cashbridgepay.com/v1/monitoring/services');
    final Map<String, dynamic> $params = <String, dynamic>{'period': period};
    final Request $request = Request(
      'GET',
      $url,
      client.baseUrl,
      parameters: $params,
    );
    return client.send<Map<String, dynamic>, Map<String, dynamic>>($request);
  }

  @override
  Future<Response<Map<String, dynamic>>> networkMonitoring(String period) {
    final Uri $url =
        Uri.parse('https://api.cashbridgepay.com/v1/monitoring/network');
    final Map<String, dynamic> $params = <String, dynamic>{'period': period};
    final Request $request = Request(
      'GET',
      $url,
      client.baseUrl,
      parameters: $params,
    );
    return client.send<Map<String, dynamic>, Map<String, dynamic>>($request);
  }
}
