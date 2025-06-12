import 'dart:io';

import 'package:chopper/chopper.dart';
import 'package:http/io_client.dart' as http;
import 'package:kashpay_pos/app/dto/bank_list.dart';
import 'package:kashpay_pos/app/dto/packages_dto.dart';
import 'package:kashpay_pos/app/dto/provider.dart';
import 'package:kashpay_pos/app/env.dart';
import 'package:kashpay_pos/app/http/helper/converter.dart';
import 'package:kashpay_pos/app/http/helper/my-interceptor.dart';
import 'package:kashpay_pos/app/model/api-response.dart';
import 'package:kashpay_pos/app/model/service.dart';
import 'package:kashpay_pos/app/model/transaction.dart';
import 'package:pretty_chopper_logger/pretty_chopper_logger.dart';

part 'payment_api_service.chopper.dart';


@ChopperApi(baseUrl: '${ENV.baseUrl}/v1')
abstract class PaymentApiService extends ChopperService {
  //***************************** HTTP REQUESTS ********************************** */

  @Get(path: '/services/{service}/providers')
  Future<Response<Map<String, dynamic>>> providers(@Path() String service);

  @Get(path: '/services/{service}/{provider}/plans')
  Future<Response<Map<String, dynamic>>> packages(@Path() String service, @Path() String provider);

  @Get(path: '/services/electricity/discos')
  Future<Response<Map<String, dynamic>>> powerPackages();

  @Post(path: '/services/{service}/validate')
  Future<Response<Map<String, dynamic>>> validateAccount(@Path() String service, @body Map<String, dynamic> payload);

  @Get(path: '/services/transfer/banks')
  Future<Response<Map<String, dynamic>>> bankList();

  @Post(path: '/services/{service}/purchase')
  Future<Response<Map<String, dynamic>>> purchase(@Path() String service, @body Map<String, dynamic> payload);

  @Post(path: '/services/transfer')
  Future<Response<Map<String, dynamic>>> transfer(@body Map<String, dynamic> payload);


  static PaymentApiService create() {
    Uri uri = Uri.parse('${ENV.baseUrl}/v1');

    final client = ChopperClient(
      baseUrl: uri,
      client: http.IOClient(
        HttpClient()..connectionTimeout = const Duration(seconds: 60),
      ),
      services: [
        _$PaymentApiService(),
      ],
      converter: const JsonSerializableConverter({
        TransactionModel: TransactionModel.fromJsonFactory,
        PackagesDto: PackagesDto.fromJsonFactory,
        BankListDto: BankListDto.fromJsonFactory,
        ProviderDto: ProviderDto.fromJsonFactory,
        ServiceModel: ServiceModel.fromJsonFactory,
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

    return _$PaymentApiService(client);
  }
}
