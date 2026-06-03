import 'dart:io';

import 'package:chopper/chopper.dart';
import 'package:http/io_client.dart' as http;
import 'package:kashpay_pos/app/env.dart';
import 'package:kashpay_pos/app/http/helper/converter.dart';
import 'package:kashpay_pos/app/http/helper/my-interceptor.dart';
import 'package:pretty_chopper_logger/pretty_chopper_logger.dart';

part 'payment_api_service.chopper.dart';


// Device-facing VAS API on the cashbridgepay backend — bill payment (airtime,
// data, electricity, cable, betting) under /bills and bank transfer under
// /transfer, both rooted at ENV.deviceApi (/v1/business/pos). Auth + business
// are derived from the device token (no X-Business-ID), same as the rest of the
// device API. See backend/docs/pos_terminal_device_integration_milestones.md.
// The legacy kashpay /v1/services/* surface is gone.
@ChopperApi(baseUrl: '${ENV.baseUrl}${ENV.deviceApi}')
abstract class PaymentApiService extends ChopperService {

  // ───────────────────────── Bill payment — lookups ─────────────────────────

  @Get(path: '/bills/data-plans')
  Future<Response<Map<String, dynamic>>> dataPlans(@Query('network') String network);

  @Get(path: '/bills/betting/providers')
  Future<Response<Map<String, dynamic>>> bettingProviders();

  @Get(path: '/bills/electricity/discos')
  Future<Response<Map<String, dynamic>>> electricityDiscos();

  @Get(path: '/bills/tv/providers')
  Future<Response<Map<String, dynamic>>> tvProviders();

  @Get(path: '/bills/tv/bouquets')
  Future<Response<Map<String, dynamic>>> tvBouquets(@Query('service_id') String serviceId);

  // ──────────────────────── Bill payment — validation ───────────────────────

  @Post(path: '/bills/validate/meter')
  Future<Response<Map<String, dynamic>>> validateMeter(@body Map<String, dynamic> payload);

  @Post(path: '/bills/validate/smart-card')
  Future<Response<Map<String, dynamic>>> validateSmartCard(@body Map<String, dynamic> payload);

  @Post(path: '/bills/validate/betting')
  Future<Response<Map<String, dynamic>>> validateBetting(@body Map<String, dynamic> payload);

  // ──────────────────────── Bill payment — purchases ────────────────────────

  @Post(path: '/bills/airtime')
  Future<Response<Map<String, dynamic>>> purchaseAirtime(@body Map<String, dynamic> payload);

  @Post(path: '/bills/data')
  Future<Response<Map<String, dynamic>>> purchaseData(@body Map<String, dynamic> payload);

  @Post(path: '/bills/electricity')
  Future<Response<Map<String, dynamic>>> purchaseElectricity(@body Map<String, dynamic> payload);

  @Post(path: '/bills/cable')
  Future<Response<Map<String, dynamic>>> purchaseCable(@body Map<String, dynamic> payload);

  @Post(path: '/bills/betting')
  Future<Response<Map<String, dynamic>>> fundBetting(@body Map<String, dynamic> payload);

  // ───────────────────────────── Bank transfer ──────────────────────────────

  @Get(path: '/transfer/banks')
  Future<Response<Map<String, dynamic>>> banks();

  @Get(path: '/transfer/beneficiaries')
  Future<Response<Map<String, dynamic>>> transferBeneficiaries();

  @Post(path: '/transfer/name-enquiry')
  Future<Response<Map<String, dynamic>>> nameEnquiry(@body Map<String, dynamic> payload);

  @Post(path: '/transfer')
  Future<Response<Map<String, dynamic>>> initiateTransfer(@body Map<String, dynamic> payload);


  static PaymentApiService create() {
    Uri uri = Uri.parse('${ENV.baseUrl}${ENV.deviceApi}');

    final client = ChopperClient(
      baseUrl: uri,
      client: http.IOClient(
        HttpClient()..connectionTimeout = const Duration(seconds: 60),
      ),
      services: [
        _$PaymentApiService(),
      ],
      // Full-envelope converter: result.body is {success, message, data} (data
      // may be an object or a list). The facade reshapes from there.
      converter: const EnvelopeJsonConverter(),
      errorConverter: const EnvelopeJsonConverter(),
      interceptors: [
        MyInterceptor(),
        CurlInterceptor(),
        PrettyChopperLogger(level: ENV.appDebug ? Level.body : Level.none),
      ],
    );

    return _$PaymentApiService(client);
  }
}
