import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import '../../../data/data/models/requests/add_beneficiary_request.dart';
import '../models/requests/validate_smart_card_request.dart';
import '../models/requests/tv_purchase_request.dart';
import '../models/responses/tv_providers_response.dart';
import '../models/responses/tv_bouquets_response.dart';
import '../models/responses/validate_smart_card_response.dart';
import '../models/responses/tv_purchase_response.dart';
import '../models/responses/tv_transactions_list_response.dart';
import '../models/responses/tv_beneficiaries_list_response.dart';
import '../models/responses/tv_beneficiary_response.dart';

part 'cable_tv_service.retrofit.dart';

@RestApi()
abstract class CableTVService {
  factory CableTVService(Dio dio, {String baseUrl}) = _CableTVService;

  @GET('/bills/tv/providers')
  Future<TVProvidersResponse> getTVProviders();

  @GET('/bills/tv/bouquets')
  Future<TVBouquetsResponse> getBouquets(@Query('service_id') String provider);

  @POST('/bills/validate/smart-card')
  Future<ValidateSmartCardResponse> validateSmartCard(
    @Body() ValidateSmartCardRequest request,
  );

  @POST('/bills/cable')
  Future<TVPurchaseResponse> purchaseSubscription(
    @Body() TVPurchaseRequest request,
    @Query('accountId') String? accountId,
  );

  @GET('/bills/recent')
  Future<TVTransactionsListResponse> getRecentTransactions({
    @Query('limit') int limit = 10,
    @Query('serviceType') String serviceType = 'TV',
  });

  @GET('/bills/beneficiaries/recent')
  Future<TVBeneficiariesListResponse> getBeneficiaries({
    @Query('limit') int limit = 10,
    @Query('serviceType') String serviceType = 'TV',
  });

  @POST('/bills/beneficiaries')
  Future<TVBeneficiaryResponse> addBeneficiary(
    @Body() AddBeneficiaryRequest request,
  );

  @DELETE('/bills/beneficiaries/{id}')
  Future<void> deleteBeneficiary(@Path('id') String id);
}
