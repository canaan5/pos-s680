import 'dart:io';

import 'package:chopper/chopper.dart';
import 'package:http/io_client.dart' as http;
import 'package:kashpay_pos/app/dto/kyc.dart';
import 'package:kashpay_pos/app/env.dart';
import 'package:kashpay_pos/app/http/helper/converter.dart';
import 'package:kashpay_pos/app/http/helper/my-interceptor.dart';
import 'package:kashpay_pos/app/model/activity.dart';
import 'package:kashpay_pos/app/model/api-response.dart';
import 'package:kashpay_pos/app/model/service.dart';
import 'package:kashpay_pos/app/model/transaction.dart';
import 'package:kashpay_pos/app/model/user.dart';
import 'package:kashpay_pos/app/model/wallet-transaction.dart';
import 'package:pretty_chopper_logger/pretty_chopper_logger.dart';

part 'user_api_service.chopper.dart';


@ChopperApi(baseUrl: '${ENV.baseUrl}/v1')
abstract class UserApiService extends ChopperService {
  //******************************** HTTP REQUESTS ********************************** */

  @Post(path: '/register')
  Future<Response<Map<String, dynamic>>> register(@body Map<String, dynamic> data);

  @Post(path: '/verify')
  Future<Response<Map<String, dynamic>>> verify(@body Map<String, dynamic> data);

  @Post(path: '/auth')
  Future<Response<UserModel>> login(@body Map<String, dynamic> data);

  @Get(path: '/request-otp/{phone}')
  Future<Response<Map>> requestOtp(@Path() String phone);

  @Post(path: '/reset-password')
  Future<Response<Map>> resetAccount(@body Map<String, dynamic> payload);

  @Post(path: '/pin-reset')
  Future<Response<Map>> resetPin(@body Map<String, dynamic> payload);

  @Get(path: '/dashboard?channel=POS')
  Future<Response<UserModel>> dashboard(@Query('serial') String serial);

  @Get(path: '/terminal/menu')
  Future<Response<List<ServiceModel>>> services(@header String deviceId);

  @Get(path: '/wallet/stats')
  Future<Response<ActivityModel>> wallet(@queryMap Map<String, String> queries);

  @Get(path: '/wallet/transactions')
  Future<Response<List<WalletTransactionModel>>> walletHistory(@queryMap Map<String, String> queries);

  @Get(path: '/transactions')
  Future<Response<List<TransactionModel>>> history(@queryMap Map<String, String> queries);

  @Post(path: '/profile')
  Future<Response<Map<String, dynamic>>> update(@body Map<String, dynamic> payload);

  @Post(path: '/profile/photo-upload')
  Future<Response<Map<String, dynamic>>> updateAvatar(@body Map<String, dynamic> file);

  @Patch(path: '/user/change-password')
  Future<Response<Map<String, dynamic>>> changePassword(@body Map<String, dynamic> payload);

  @Post(path: '{route}')
  Future<Response<Map<String, dynamic>>> changePin(@body Map<String, dynamic> payload, @Path() String route);

  @Patch(path: '/user/fcm-token')
  Future<Response<Map<String, dynamic>>> updateFcmToken(@body Map<String, dynamic> payload);

  @Get(path: '/kyc/all')
  Future<Response<List<KycDto>>> kyc();

  @Post(path: '/kyc/upgrade')
  Future<Response<Map<String, dynamic>>> kycUpgrade(@body Map<String, dynamic> payload);

  @Post(path: '/user/upgrade')
  Future<Response<Map<String, dynamic>>> userUpgrade(@body Map<String, dynamic> data);

  @Get(path: '/key-download/{serial}')
  Future<Response<Map<String, dynamic>>> keyDownload(@Path() String serial);

  @Post(path: '/services/card/purchase')
  Future<Response<Map<String, dynamic>>> cashOut(@body Map<String, dynamic> data);

  @Post(path: '/app-update/check')
  Future<Response<Map<String, dynamic>>> appUpdate(@body Map<String, dynamic> data);

  @Post(path: '/app-update/download')
  Future<Response<Map<String, dynamic>>> download(@body Map<String, dynamic> data);

  @Post(path: '/transactions/{reference}/requery', optionalBody: true)
  Future<Response<TransactionModel>> requeryTransaction(@Path() String reference);

  @Get(path: '/ws-token')
  Future<Response<Map<String, dynamic>>> webToken();


  static UserApiService create() {
    Uri uri = Uri.parse('${ENV.baseUrl}/v1');

    final client = ChopperClient(
      baseUrl: uri,
      client: http.IOClient(
        HttpClient()..connectionTimeout = const Duration(seconds: 60),
      ),
      services: [
        _$UserApiService(),
      ],
      converter: const JsonSerializableConverter({
        UserModel: UserModel.fromJsonFactory,
        TransactionModel: TransactionModel.fromJsonFactory,
        KycDto: KycDto.fromJsonFactory,
        ServiceModel: ServiceModel.fromJsonFactory,
        ActivityModel: ActivityModel.fromJsonFactory,
        WalletTransactionModel: WalletTransactionModel.fromJsonFactory,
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

    return _$UserApiService(client);
  }
}
// log('req:: ${$request}');
// var r = client.send<UserModel, UserModel>($request);
// r.then((v) => print(v));
// return r;
