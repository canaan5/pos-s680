import 'package:dio/dio.dart';
import '../../../../core/network/api_error_handler.dart';
import '../services/transfer_service.dart';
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

class TransferRepository {
  final TransferService _service;

  TransferRepository(this._service);

  Future<TransferResponse> processTransfer(TransferRequest request) async {
    try {
      return await _service.processTransfer(request);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<TransferResponse> processExternalTransfer(
    ExternalTransferRequest request,
  ) async {
    try {
      return await _service.processExternalTransfer(request);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<ValidateAccountResponse> validateAccount(
    ValidateAccountRequest request,
  ) async {
    try {
      return await _service.validateAccount(request);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<CalculateFeeResponse> calculateFee(CalculateFeeRequest request) async {
    try {
      return await _service.calculateFee(request);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<BeneficiaryResponse>> getBeneficiaries() async {
    try {
      return await _service.getBeneficiaries();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<BeneficiaryResponse> saveBeneficiary(
    SaveBeneficiaryRequest request,
  ) async {
    try {
      return await _service.saveBeneficiary(request);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<BankResponse>> getBanks() async {
    try {
      return await _service.getBanks();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<BankResponse>> getLikelyBanks() async {
    try {
      return await _service.getLikelyBanks();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  String _handleError(DioException error) {
    if (error.response != null) {
      final statusCode = error.response!.statusCode;
      final data = error.response!.data;

      // Handle specific status codes
      switch (statusCode) {
        case 400:
          if (data is Map && data['message'] != null) {
            return ApiErrorHandler.sanitizeMessage(data['message'],
                statusCode: statusCode);
          }
          return 'Invalid request. Please check your input.';
        case 401:
          return 'Session expired. Please login again.';
        case 404:
          return 'Account not found. Please verify the details.';
        case 429:
          return 'Please wait before making another transfer.';
        case 500:
          return 'Server error. Please try again later.';
        default:
          if (data is Map && data['message'] != null) {
            return ApiErrorHandler.sanitizeMessage(data['message'],
                statusCode: statusCode);
          }
          return 'An error occurred. Please try again.';
      }
    }

    // Network errors
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout) {
      return 'Connection timeout. Please check your internet.';
    }

    if (error.type == DioExceptionType.unknown) {
      return 'No internet connection. Please check your network.';
    }

    return 'An unexpected error occurred.';
  }
}
