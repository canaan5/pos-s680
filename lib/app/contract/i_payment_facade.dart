import 'core/failures.dart';
import 'package:dartz/dartz.dart';


abstract class IPaymentFacade {

  Future<Either<ServerFailure, Map<String, dynamic>>> providers({required String service});


  Future<Either<ServerFailure, Map<String, dynamic>>> packages({required String service, required String provider});


  Future<Either<ServerFailure, Map<String, dynamic>>> powerPackages();


  Future<Either<ServerFailure, Map<String, dynamic>>> validateAccount({required String service, required Map<String, dynamic> payload});


  Future<Either<ServerFailure, Map<String, dynamic>>> bankList();


  Future<Either<ServerFailure, Map<String, dynamic>>> purchase({required String service, required Map<String, dynamic> payload});


  Future<Either<ServerFailure, Map<String, dynamic>>> transfer({required Map<String, dynamic> payload});
}
