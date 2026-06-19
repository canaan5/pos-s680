import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import '../models/requests/transfer_request.dart';
import '../models/requests/external_transfer_request.dart';
import '../models/requests/validate_account_request.dart';
import '../models/requests/calculate_fee_request.dart';
import '../models/requests/save_beneficiary_request.dart';
import '../models/responses/transfer_response.dart';
import '../models/responses/validate_account_response.dart';
import '../models/responses/calculate_fee_response.dart';
import '../models/responses/bank_response.dart';
import '../models/responses/beneficiary_response.dart';

part 'transfer_service.retrofit.dart';

@RestApi()
abstract class TransferService {
  factory TransferService(Dio dio, {String baseUrl}) = _TransferService;

  @POST('/transfer')
  Future<TransferResponse> processTransfer(@Body() TransferRequest request);

  @POST('/transfer')
  Future<TransferResponse> processExternalTransfer(
    @Body() ExternalTransferRequest request,
  );

  @POST('/transfer/name-enquiry')
  Future<ValidateAccountResponse> validateAccount(
    @Body() ValidateAccountRequest request,
  );

  @POST('/transfer/calculate-fee')
  Future<CalculateFeeResponse> calculateFee(
    @Body() CalculateFeeRequest request,
  );

  @GET('/transfer/beneficiaries')
  Future<List<BeneficiaryResponse>> getBeneficiaries();

  @POST('/transfer/beneficiaries')
  Future<BeneficiaryResponse> saveBeneficiary(
    @Body() SaveBeneficiaryRequest request,
  );

  @GET('/transfer/banks')
  Future<List<BankResponse>> getBanks();

  @GET('/transfer/likely-banks')
  Future<List<BankResponse>> getLikelyBanks();
}
