import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import '../models/bill_fee_response.dart';

part 'bill_fee_service.retrofit.dart';

/// Shared Retrofit service used to preview the fee for any bill payment
/// before the user confirms. Calls POST /billpayments/calculate-fee.
@RestApi()
abstract class BillFeeService {
  factory BillFeeService(Dio dio, {String baseUrl}) = _BillFeeService;

  @POST('/bills/calculate-fee')
  Future<BillFeeResponse> calculateBillFee(@Body() Map<String, dynamic> body);
}
