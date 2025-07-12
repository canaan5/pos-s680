import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:kashpay_pos/app/dto/monitoring_dto.dart';
import 'package:kashpay_pos/app/http/api/client/monitoring/monitoring_api_service.dart';
import 'package:kashpay_pos/app/contract/core/failures.dart';

abstract class IMonitoringFacade {
  Future<Either<ServerFailure, Map<String, dynamic>>> serviceMonitoring({required String period});
  Future<Either<ServerFailure, Map<String, dynamic>>> networkMonitoring({required String period});
}

@LazySingleton(as: IMonitoringFacade)
class MonitoringFacade implements IMonitoringFacade {
  final MonitoringApiService _apiService;

  MonitoringFacade(this._apiService);

  @override
  Future<Either<ServerFailure, Map<String, dynamic>>> serviceMonitoring({required String period}) async {
    try {
      final response = await _apiService.serviceMonitoring(period);

      if (response.isSuccessful) {
        return Right(response.body!);
      } else {
        return Left(ServerFailure.apiFailure(
          success: false,
          message: response.error.toString(),
        ));
      }
    } catch (e) {
      return Left(ServerFailure.serverError(message: e.toString()));
    }
  }

  @override
  Future<Either<ServerFailure, Map<String, dynamic>>> networkMonitoring({required String period}) async {
    try {
      final response = await _apiService.networkMonitoring(period);

      if (response.isSuccessful) {
        return Right(response.body!);
      } else {
        return Left(ServerFailure.apiFailure(
          success: false,
          message: response.error.toString(),
        ));
      }
    } catch (e) {
      return Left(ServerFailure.serverError(message: e.toString()));
    }
  }
}
