import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import '../models/requests/data_purchase_request.dart';
import '../models/requests/add_beneficiary_request.dart';
import '../models/responses/data_purchase_response.dart';
import '../models/responses/data_beneficiary_response.dart';
import '../models/responses/data_transactions_list_response.dart';
import '../models/responses/data_beneficiaries_list_response.dart';
import '../models/responses/data_plans_response.dart';

part 'data_service.retrofit.dart';

@RestApi()
abstract class DataService {
  factory DataService(Dio dio, {String baseUrl}) = _DataService;

  @POST('/bills/data')
  Future<DataPurchaseResponse> purchaseData(
    @Body() DataPurchaseRequest request,
    @Query('accountId') String? accountId,
  );

  @GET('/bills/data-plans')
  Future<DataPlansResponse> getPlans(@Query('network') String provider);

  @GET('/bills/recent')
  Future<DataTransactionsListResponse> getRecentTransactions({
    @Query('limit') int limit = 10,
    @Query('serviceType') String serviceType = 'DATA',
  });

  @GET('/bills/beneficiaries/recent')
  Future<DataBeneficiariesListResponse> getBeneficiaries({
    @Query('limit') int limit = 10,
    @Query('serviceType') String serviceType = 'DATA',
  });

  @POST('/bills/beneficiaries')
  Future<DataBeneficiaryResponse> addBeneficiary(
    @Body() AddBeneficiaryRequest request,
  );

  @DELETE('/bills/beneficiaries/{id}')
  Future<void> deleteBeneficiary(@Path('id') String id);
}
