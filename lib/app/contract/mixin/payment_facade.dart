import 'package:chopper/chopper.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:kashpay_pos/app/contract/core/failures.dart';
import 'package:kashpay_pos/app/contract/i_payment_facade.dart';
import 'package:kashpay_pos/app/di/service_locator.dart';
import 'package:kashpay_pos/app/http/api/client/payment/payment_api_service.dart';
import 'package:kashpay_pos/app/http/api/exceptions/api_exception.dart';
import 'package:kashpay_pos/app/model/api-response.dart';



@LazySingleton(as: IPaymentFacade)
class PaymentFacade with HttpHandlerMixin implements IPaymentFacade {


  @override
  Future<Either<ServerFailure, Map<String, dynamic>>> providers({required String service}) async {
    Response? result;
    try {
      final result = await getIt<PaymentApiService>().providers(service);

      if (result.isSuccessful) {
        return right(result.body!);
      } else {
        final ApiResponse response = ApiResponse.fromJson(result.error as Map<String, dynamic>);
        return left(ServerFailure.apiFailure(success: response.success, message: response.message, data: response.data, errors: response.errors));
      }
    } catch (e) {
      return left(ServerFailure.serverError(message: catchExceptions(result, e)));
    }
  }

  @override
  Future<Either<ServerFailure, Map<String, dynamic>>> packages({required String service, required String provider}) async {
    Response? result;
    try {
      final result = await getIt<PaymentApiService>().packages(service, provider);

      if (result.isSuccessful) {
        return right(result.body!);
      } else {
        final ApiResponse response = ApiResponse.fromJson(result.error as Map<String, dynamic>);
        return left(ServerFailure.apiFailure(success: response.success, message: response.message, data: response.data, errors: response.errors));
      }
    } catch (e) {
      return left(ServerFailure.serverError(message: catchExceptions(result, e)));
    }
  }

  @override
  Future<Either<ServerFailure, Map<String, dynamic>>> powerPackages() async {
    Response? result;
    try {
      final result = await getIt<PaymentApiService>().powerPackages();

      if (result.isSuccessful) {
        return right(result.body!);
      } else {
        final ApiResponse response = ApiResponse.fromJson(result.error as Map<String, dynamic>);
        return left(ServerFailure.apiFailure(success: response.success, message: response.message, data: response.data, errors: response.errors));
      }
    } catch (e) {
      return left(ServerFailure.serverError(message: catchExceptions(result, e)));
    }
  }

  @override
  Future<Either<ServerFailure, Map<String, dynamic>>> validateAccount({required String service, required Map<String, dynamic> payload}) async {
    Response? result;
    try {
      final result = await getIt<PaymentApiService>().validateAccount(service, payload);

      if (result.isSuccessful) {
        return right(result.body!);
      } else {
        final ApiResponse response = ApiResponse.fromJson(result.error as Map<String, dynamic>);
        return left(ServerFailure.apiFailure(success: response.success, message: response.message, data: response.data, errors: response.errors));
      }
    } catch (e) {
      return left(ServerFailure.serverError(message: catchExceptions(result, e)));
    }
  }

  @override
  Future<Either<ServerFailure, Map<String, dynamic>>> bankList() async {
    Response? result;
    try {
      final result = await getIt<PaymentApiService>().bankList();

      if (result.isSuccessful) {
        return right(result.body!);
      } else {
        final ApiResponse response = ApiResponse.fromJson(result.error as Map<String, dynamic>);
        return left(ServerFailure.apiFailure(success: response.success, message: response.message, data: response.data, errors: response.errors));
      }
    } catch (e) {
      return left(ServerFailure.serverError(message: catchExceptions(result, e)));
    }
  }


  @override
  Future<Either<ServerFailure, Map<String, dynamic>>> purchase({required String service, required Map<String, dynamic> payload}) async {
    Response? result;
    try {
      final result = await getIt<PaymentApiService>().purchase(service, payload);

      if (result.isSuccessful) {
        return right(result.body!);
      } else {
        final ApiResponse response = ApiResponse.fromJson(result.error as Map<String, dynamic>);
        return left(ServerFailure.apiFailure(success: response.success, message: response.message, data: response.data, errors: response.errors));
      }
    } catch (e) {
      return left(ServerFailure.serverError(message: catchExceptions(result, e)));
    }
  }


  @override
  Future<Either<ServerFailure, Map<String, dynamic>>> transfer({required Map<String, dynamic> payload}) async {
    Response? result;
    try {
      final result = await getIt<PaymentApiService>().transfer(payload);

      if (result.isSuccessful) {
        return right(result.body!);
      } else {
        final ApiResponse response = ApiResponse.fromJson(result.error as Map<String, dynamic>);
        return left(ServerFailure.apiFailure(success: response.success, message: response.message, data: response.data, errors: response.errors));
      }
    } catch (e) {
      return left(ServerFailure.serverError(message: catchExceptions(result, e)));
    }
  }
}
