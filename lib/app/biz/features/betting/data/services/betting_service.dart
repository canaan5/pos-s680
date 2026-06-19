import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import '../models/requests/betting_fund_request.dart';
import '../models/requests/validate_betting_request.dart';
import '../models/responses/betting_provider_response.dart';
import '../models/responses/validate_betting_response.dart';
import '../models/responses/betting_response.dart';

part 'betting_service.retrofit.dart';

@RestApi()
abstract class BettingService {
  factory BettingService(Dio dio, {String baseUrl}) = _BettingService;

  @GET('/bills/betting/providers')
  Future<BettingProviderResponse> getBettingProviders();

  @POST('/bills/validate/betting')
  Future<ValidateBettingResponse> validateBettingAccount(
    @Body() ValidateBettingRequest request,
  );

  @POST('/bills/betting')
  Future<BettingResponse> fundBettingAccount(
    @Body() BettingFundRequest request,
    @Query('accountId') String? accountId,
  );
}
