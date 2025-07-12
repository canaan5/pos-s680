import 'package:dartz/dartz.dart';
import 'package:kashpay_pos/app/dto/kyc.dart';
import 'package:kashpay_pos/app/model/activity.dart';
import 'package:kashpay_pos/app/model/transaction.dart';
import 'package:kashpay_pos/app/model/user.dart';
import 'package:kashpay_pos/app/model/wallet-transaction.dart';

import '../model/service.dart';
import 'core/failures.dart';

abstract class IUserFacade {
  Future<Either<ServerFailure, Map<String, dynamic>>> register({required Map<String, dynamic> payload});

  Future<Either<ServerFailure, Map<String, dynamic>>> verify({required Map<String, dynamic> payload});

  Future<Either<ServerFailure, UserModel>> login({required Map<String, dynamic> payload});

  Future<Either<ServerFailure, UserModel>> dashboard({required String serial});

  Future<Either<ServerFailure, ActivityModel>> wallet({required Map<String, String> queries});

  Future<Either<ServerFailure, List<ServiceModel>>> services({required String deviceId});

  Future<Either<ServerFailure, List<WalletTransactionModel>>> walletHistory({required Map<String, String> queries});

  Future<Either<ServerFailure, List<TransactionModel>>> history({required Map<String, String> queries});

  Future<Either<ServerFailure, Map<String, dynamic>>> update({required Map<String, dynamic> payload});

  Future<Either<ServerFailure, Map<String, dynamic>>> updateAvatar({required Map<String, dynamic> payload});

  Future<Either<ServerFailure, Map<String, dynamic>>> changePassword({required Map<String, dynamic> payload});

  Future<Either<ServerFailure, Map<String, dynamic>>> changePin({required Map<String, dynamic> payload, required String route});

  Future<Either<ServerFailure, Map<String, dynamic>>> updateFcmToken({required Map<String, dynamic> payload});

  Future<Either<ServerFailure, Map>> requestOtp({required String phone});

  Future<Either<ServerFailure, dynamic>> resetAccount({required Map<String, dynamic> payload});

  Future<Either<ServerFailure, dynamic>> resetPin({required Map<String, dynamic> payload});

  Future<Either<ServerFailure, List<KycDto>>> kyc();

  Future<Either<ServerFailure, Map<String, dynamic>>> kycUpgrade({ required Map<String, dynamic> payload });

  Future<Either<ServerFailure, Map<String, dynamic>>> userUpgrade({required Map<String, dynamic> payload});

  Future<Either<ServerFailure, Map<String, dynamic>>> keyDownload({required String serial});

  Future<Either<ServerFailure, Map<String, dynamic>>> cashOut({required Map<String, dynamic> payload});

  Future<Either<ServerFailure, Map<String, dynamic>>> appUpdate({required Map<String, dynamic> payload});

  Future<Either<ServerFailure, Map<String, dynamic>>> downloadCount({required Map<String, dynamic> payload});

  Future<Either<ServerFailure, TransactionModel>> requeryTransaction({required String reference});

  Future<Either<ServerFailure, Map<String, dynamic>>> webToken();
}
