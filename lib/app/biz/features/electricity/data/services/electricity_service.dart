import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import '../models/requests/electricity_purchase_request.dart';
import '../models/requests/validate_meter_request.dart';
import '../models/responses/electricity_provider_response.dart';
import '../models/responses/validate_meter_response.dart';
import '../models/responses/electricity_purchase_response.dart';

part 'electricity_service.retrofit.dart';

@RestApi()
abstract class ElectricityService {
  factory ElectricityService(Dio dio, {String baseUrl}) = _ElectricityService;

  @GET('/bills/electricity/discos')
  Future<ElectricityProviderResponse> getElectricityProviders();

  @POST('/bills/validate/meter')
  Future<ValidateMeterResponse> validateMeter(
    @Body() ValidateMeterRequest request,
  );

  @POST('/bills/electricity')
  Future<ElectricityPurchaseResponse> purchaseElectricity(
    @Body() ElectricityPurchaseRequest request,
    @Query('accountId') String? accountId,
  );
}
