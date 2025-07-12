import 'package:chopper/chopper.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:kashpay_pos/app/contract/core/failures.dart';
import 'package:kashpay_pos/app/contract/i_user_facade.dart';
import 'package:kashpay_pos/app/di/service_locator.dart';
import 'package:kashpay_pos/app/dto/kyc.dart';
import 'package:kashpay_pos/app/http/api/client/user/user_api_service.dart';
import 'package:kashpay_pos/app/http/api/exceptions/api_exception.dart';
import 'package:kashpay_pos/app/model/activity.dart';
import 'package:kashpay_pos/app/model/api-response.dart';
import 'package:kashpay_pos/app/model/transaction.dart';
import 'package:kashpay_pos/app/model/user.dart';
import 'package:kashpay_pos/app/model/wallet-transaction.dart';

import '../../model/service.dart';



@LazySingleton(as: IUserFacade)
class UserFacade with HttpHandlerMixin implements IUserFacade {

  @override
  Future<Either<ServerFailure, Map<String, dynamic>>> register({required Map<String, dynamic> payload}) async {
    Response? result;
    try {
      final result = await getIt<UserApiService>().register(payload);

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
  Future<Either<ServerFailure, Map<String, dynamic>>> verify({required Map<String, dynamic> payload}) async {
    Response? result;
    try {
      final result = await getIt<UserApiService>().verify(payload);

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
  Future<Either<ServerFailure, UserModel>> login({required Map<String, dynamic> payload}) async {
    Response? result;
    try {
      final result = await getIt<UserApiService>().login(payload);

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
  Future<Either<ServerFailure, UserModel>> dashboard({required String serial}) async {
    Response? result;
    try {
      print('SERIAL::::: $serial');
      final result = await getIt<UserApiService>().dashboard(serial);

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
  Future<Either<ServerFailure, ActivityModel>> wallet({required Map<String, String> queries}) async {
    Response? result;
    try {
      final result = await getIt<UserApiService>().wallet(queries);

      if (result.isSuccessful) {
        return right(result.body!);
      } else {
        final ApiResponse response = ApiResponse.fromJson(result.error as Map<String, dynamic>);
        return left(ServerFailure.apiFailure(success: response.success, message: response.message, data: response.data));
      }
    } catch (e) {
      return left(ServerFailure.serverError(message: catchExceptions(result, e)));
    }
  }

  @override
  Future<Either<ServerFailure, List<WalletTransactionModel>>> walletHistory({required Map<String, String> queries}) async {
    Response? result;
    try {
      final result = await getIt<UserApiService>().walletHistory(queries);

      if (result.isSuccessful) {
        return right(result.body!);
      } else {
        final ApiResponse response = ApiResponse.fromJson(result.error as Map<String, dynamic>);
        return left(ServerFailure.apiFailure(success: response.success, message: response.message, data: response.data));
      }
    } catch (e) {
      return left(ServerFailure.serverError(message: catchExceptions(result, e)));
    }
  }


  @override
  Future<Either<ServerFailure, List<TransactionModel>>> history({required Map<String, String> queries}) async {
    Response? result;
    try {
      final result = await getIt<UserApiService>().history(queries);

      if (result.isSuccessful) {
        return right(result.body!);
      } else {
        final ApiResponse response = ApiResponse.fromJson(result.error as Map<String, dynamic>);
        return left(ServerFailure.apiFailure(success: response.success, message: response.message, data: response.data));
      }
    } catch (e) {
      return left(ServerFailure.serverError(message: catchExceptions(result, e)));
    }
  }

  @override
  Future<Either<ServerFailure, List<ServiceModel>>> services({required String deviceId}) async {
    Response? result;
    try {
      final result = await getIt<UserApiService>().services(deviceId);

      if (result.isSuccessful) {
        return right(result.body!);
      } else {
        final ApiResponse response = ApiResponse.fromJson(result.error as Map<String, dynamic>);
        return left(ServerFailure.apiFailure(success: response.success, message: response.message, data: response.data));
      }
    } catch (e) {
      return left(ServerFailure.serverError(message: catchExceptions(result, e)));
    }
  }


  @override
  Future<Either<ServerFailure, Map<String, dynamic>>> update({required Map<String, dynamic> payload}) async {
    Response? result;
    try {
      final result = await getIt<UserApiService>().update(payload, );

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
  Future<Either<ServerFailure, Map<String, dynamic>>> updateAvatar({required Map<String, dynamic> payload}) async {
    Response? result;
    try {

      final result = await getIt<UserApiService>().updateAvatar(payload, );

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
  Future<Either<ServerFailure, Map<String, dynamic>>> changePassword({required Map<String, dynamic> payload}) async {
    Response? result;
    try {
      final result = await getIt<UserApiService>().changePassword(payload, );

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
  Future<Either<ServerFailure, Map<String, dynamic>>> changePin({required Map<String, dynamic> payload, required String route}) async {
    Response? result;
    try {
      final result = await getIt<UserApiService>().changePin(payload, route);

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
  Future<Either<ServerFailure, Map<String, dynamic>>> updateFcmToken({required Map<String, dynamic> payload}) async {
    Response? result;
    try {
      final result = await getIt<UserApiService>().updateFcmToken(payload, );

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
  Future<Either<ServerFailure, Map>> requestOtp({required String phone}) async {
    Response? result;
    try {
      final result = await getIt<UserApiService>().requestOtp(phone);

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
  Future<Either<ServerFailure, dynamic>> resetAccount({required Map<String, dynamic> payload}) async {
    Response? result;
    try {
      final result = await getIt<UserApiService>().resetAccount(payload);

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
  Future<Either<ServerFailure, dynamic>> resetPin({required Map<String, dynamic> payload}) async {
    Response? result;
    try {
      final result = await getIt<UserApiService>().resetPin(payload);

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
  Future<Either<ServerFailure, List<KycDto>>> kyc() async {
    Response? result;
    try {
      final result = await getIt<UserApiService>().kyc();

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
  Future<Either<ServerFailure, Map<String, dynamic>>> kycUpgrade({required Map<String, dynamic> payload}) async {
    Response? result;
    try {
      final result = await getIt<UserApiService>().kycUpgrade(payload, );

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
  Future<Either<ServerFailure, Map<String, dynamic>>> userUpgrade({required Map<String, dynamic> payload}) async {
    Response? result;
    try {
      final result = await getIt<UserApiService>().userUpgrade(payload, );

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
  Future<Either<ServerFailure, Map<String, dynamic>>> keyDownload({required String serial}) async {
    Response? result;
    try {
      final result = await getIt<UserApiService>().keyDownload(serial);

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
  Future<Either<ServerFailure, Map<String, dynamic>>> cashOut({required Map<String, dynamic> payload}) async {
    Response? result;
    try {
      final result = await getIt<UserApiService>().cashOut(payload, );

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
  Future<Either<ServerFailure, Map<String, dynamic>>> appUpdate({required Map<String, dynamic> payload}) async {
    Response? result;
    try {
      final result = await getIt<UserApiService>().appUpdate(payload);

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
  Future<Either<ServerFailure, Map<String, dynamic>>> downloadCount({required Map<String, dynamic> payload}) async {
    Response? result;
    try {
      final result = await getIt<UserApiService>().download(payload);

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
  Future<Either<ServerFailure, Map<String, dynamic>>> webToken() async {
    Response? result;
    try {
      final result = await getIt<UserApiService>().webToken();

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
  Future<Either<ServerFailure, TransactionModel>> requeryTransaction({required String reference}) async {
    Response? result;
    try {
      final result = await getIt<UserApiService>().requeryTransaction(reference);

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
