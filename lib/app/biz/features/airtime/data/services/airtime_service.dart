import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import '../models/requests/airtime_purchase_request.dart';
import '../models/requests/add_beneficiary_request.dart';
import '../models/responses/airtime_purchase_response.dart';
import '../models/responses/airtime_beneficiary_response.dart';
import '../models/responses/airtime_transactions_list_response.dart';
import '../models/responses/airtime_beneficiaries_list_response.dart';

part 'airtime_service.retrofit.dart';

@RestApi()
abstract class AirtimeService {
  factory AirtimeService(Dio dio, {String baseUrl}) = _AirtimeService;

  @POST('/bills/airtime')
  Future<AirtimePurchaseResponse> purchaseAirtime(
    @Body() AirtimePurchaseRequest request,
    @Query('accountId') String? accountId,
  );

  @GET('/bills/recent')
  Future<AirtimeTransactionsListResponse> getRecentTransactions({
    @Query('limit') int limit = 10,
    @Query('serviceType') String serviceType = 'AIRTIME',
  });

  @GET('/bills/beneficiaries/recent')
  Future<AirtimeBeneficiariesListResponse> getBeneficiaries({
    @Query('limit') int limit = 10,
    @Query('serviceType') String serviceType = 'AIRTIME',
  });

  @POST('/bills/beneficiaries')
  Future<AirtimeBeneficiaryResponse> addBeneficiary(
    @Body() AddBeneficiaryRequest request,
  );

  @DELETE('/bills/beneficiaries/{id}')
  Future<void> deleteBeneficiary(@Path('id') String id);
}
