import 'dart:io';

import 'package:chopper/chopper.dart';
import 'package:http/io_client.dart' as http;
import 'package:kashpay_pos/app/dto/monitoring_dto.dart';
import 'package:kashpay_pos/app/env.dart';
import 'package:kashpay_pos/app/http/helper/converter.dart';
import 'package:kashpay_pos/app/http/helper/my-interceptor.dart';
import 'package:kashpay_pos/app/model/api-response.dart';
import 'package:pretty_chopper_logger/pretty_chopper_logger.dart';

part 'monitoring_api_service.chopper.dart';

@ChopperApi(baseUrl: '${ENV.baseUrl}/v1')
abstract class MonitoringApiService extends ChopperService {
  //***************************** HTTP REQUESTS ********************************** */

  @Get(path: '/monitoring/services')
  Future<Response<Map<String, dynamic>>> serviceMonitoring(@Query('period') String period);

  @Get(path: '/monitoring/network')
  Future<Response<Map<String, dynamic>>> networkMonitoring(@Query('period') String period);

  static MonitoringApiService create() {
    Uri uri = Uri.parse('${ENV.baseUrl}/v1');

    final client = ChopperClient(
      baseUrl: uri,
      client: http.IOClient(
        HttpClient()..connectionTimeout = const Duration(seconds: 60),
      ),
      services: [
        _$MonitoringApiService(),
      ],
      converter: const JsonSerializableConverter({
        MonitoringProviderDto: MonitoringProviderDto.fromJsonFactory,
        MonitoringCategoryDto: MonitoringCategoryDto.fromJsonFactory,
        MonitoringResponseDto: MonitoringResponseDto.fromJsonFactory,
      }),
      errorConverter: const JsonSerializableConverter({
        ApiResponse: ApiResponse.fromJsonFactory,
      }),
      interceptors: [
        MyInterceptor(),
        CurlInterceptor(),
        PrettyChopperLogger(level: ENV.appDebug ? Level.body : Level.none),
      ],
    );

    return _$MonitoringApiService(client);
  }
}
