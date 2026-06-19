import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kashpay_pos/app/biz/core/services/device_pin.dart';
import '../../../../core/network/dio_provider.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/network/api_error_handler.dart';
import '../../data/services/transfer_service.dart';
import '../../data/repositories/transfer_repository.dart';
import '../../data/models/responses/bank_response.dart';
import '../../data/models/responses/beneficiary_response.dart';
import '../../data/models/requests/validate_account_request.dart';
import '../../data/models/requests/calculate_fee_request.dart';
import '../../data/models/requests/transfer_request.dart';
import '../../data/models/requests/external_transfer_request.dart';
import '../../data/models/requests/save_beneficiary_request.dart';
import '../../data/models/responses/validate_account_response.dart';
import '../../data/models/responses/calculate_fee_response.dart';
import '../../data/models/responses/transfer_response.dart';

// Transfer Service Provider
final transferServiceProvider = Provider<TransferService>((ref) {
  final dio = ref.watch(dioProvider);
  return TransferService(dio, baseUrl: AppConfig.baseUrl);
});

// Transfer Repository Provider
final transferRepositoryProvider = Provider<TransferRepository>((ref) {
  final service = ref.watch(transferServiceProvider);
  return TransferRepository(service);
});

// Bank List Provider
final bankListProvider = FutureProvider<List<BankResponse>>((ref) async {
  final repository = ref.watch(transferRepositoryProvider);
  return await repository.getBanks();
});

// Likely Banks Provider
final likelyBanksProvider = FutureProvider<List<BankResponse>>((ref) async {
  final repository = ref.watch(transferRepositoryProvider);
  return await repository.getLikelyBanks();
});

// Beneficiaries Provider
final beneficiariesProvider = FutureProvider<List<BeneficiaryResponse>>((
  ref,
) async {
  final repository = ref.watch(transferRepositoryProvider);
  return await repository.getBeneficiaries();
});

// Transfer State
class TransferState {
  final bool isLoading;
  final String? error;
  final ValidateAccountResponse? validatedAccount;
  final CalculateFeeResponse? feeCalculation;
  final TransferResponse? transferResult;
  final String? selectedBankCode;
  final String? accountNumber;
  final double? amount;
  final String? note;

  const TransferState({
    this.isLoading = false,
    this.error,
    this.validatedAccount,
    this.feeCalculation,
    this.transferResult,
    this.selectedBankCode,
    this.accountNumber,
    this.amount,
    this.note,
  });

  TransferState copyWith({
    bool? isLoading,
    String? error,
    ValidateAccountResponse? validatedAccount,
    CalculateFeeResponse? feeCalculation,
    TransferResponse? transferResult,
    String? selectedBankCode,
    String? accountNumber,
    double? amount,
    String? note,
  }) {
    return TransferState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      validatedAccount: validatedAccount ?? this.validatedAccount,
      feeCalculation: feeCalculation ?? this.feeCalculation,
      transferResult: transferResult ?? this.transferResult,
      selectedBankCode: selectedBankCode ?? this.selectedBankCode,
      accountNumber: accountNumber ?? this.accountNumber,
      amount: amount ?? this.amount,
      note: note ?? this.note,
    );
  }
}

// Transfer Notifier
class TransferNotifier extends StateNotifier<TransferState> {
  final TransferRepository _repository;

  TransferNotifier(this._repository) : super(const TransferState());

  void updateBankCode(String bankCode) {
    state = state.copyWith(selectedBankCode: bankCode);
  }

  void updateAccountNumber(String accountNumber) {
    state = state.copyWith(accountNumber: accountNumber);
  }

  void updateAmount(double amount) {
    state = state.copyWith(amount: amount);
  }

  void updateNote(String note) {
    state = state.copyWith(note: note);
  }

  Future<bool> validateAccount(String accountNumber, String bankCode) async {
    state = state.copyWith(
      isLoading: true,
      error: null,
      selectedBankCode: bankCode,
    );

    try {
      final request = ValidateAccountRequest(
        accountNumber: accountNumber,
        bankCode: bankCode,
      );

      final response = await _repository.validateAccount(request);
      state = state.copyWith(validatedAccount: response, isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(
        error: ApiErrorHandler.getUserMessage(e),
        isLoading: false,
        validatedAccount: null,
      );
      return false;
    }
  }

  Future<bool> calculateFee(double amount, String bankCode) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final request = CalculateFeeRequest(
        amount: amount,
        currency: 'NGN',
        bankCode: bankCode,
      );

      final response = await _repository.calculateFee(request);
      state = state.copyWith(feeCalculation: response, isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(error: ApiErrorHandler.getUserMessage(e), isLoading: false);
      return false;
    }
  }

  Future<bool> processTransfer({
    required String sourceAccountId,
    required String destinationAccountNumber,
    required String destinationBankCode,
    required double amount,
    required String transactionPin,
    String? note,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      // PIN gate: device transfer endpoint doesn't verify the body PIN server-side.
      await verifyDeviceTransactionPin(transactionPin);
      final TransferResponse response;

      if (destinationBankCode == '090634') {
        // Internal CashbridgePay-to-CashbridgePay transfer (090634 = Cashbridge MFB CBN code)
        final request = TransferRequest(
          sourceAccountId: sourceAccountId,
          destinationAccountNumber: destinationAccountNumber,
          destinationBankCode: destinationBankCode,
          amount: amount,
          currency: 'NGN',
          note: note,
          transactionPin: transactionPin,
        );
        response = await _repository.processTransfer(request);
      } else {
        // External bank transfer — needs account name and name enquiry ref from validation
        final validatedAccount = state.validatedAccount;
        final request = ExternalTransferRequest(
          sourceAccountId: sourceAccountId,
          destinationAccountNumber: destinationAccountNumber,
          destinationBankCode: destinationBankCode,
          destinationAccountName: validatedAccount?.accountName ?? '',
          nameEnquiryRef: validatedAccount?.nameEnquiryRef ?? '',
          amount: amount,
          currency: 'NGN',
          note: note,
          transactionPin: transactionPin,
        );
        response = await _repository.processExternalTransfer(request);
      }

      state = state.copyWith(transferResult: response, isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(error: ApiErrorHandler.getUserMessage(e), isLoading: false);
      return false;
    }
  }

  Future<bool> saveBeneficiary({
    required String accountNumber,
    required String accountName,
    required String bankName,
    required String bankCode,
  }) async {
    try {
      final request = SaveBeneficiaryRequest(
        accountNumber: accountNumber,
        accountName: accountName,
        bankName: bankName,
        bankCode: bankCode,
      );
      await _repository.saveBeneficiary(request);
      return true;
    } catch (e) {
      // Silently fail — beneficiary save is not critical
      return false;
    }
  }

  void clearError() {
    state = state.copyWith(error: null);
  }

  void clearValidatedAccount() {
    state = TransferState(
      isLoading: state.isLoading,
      error: null,
      validatedAccount: null,
      feeCalculation: state.feeCalculation,
      transferResult: state.transferResult,
      selectedBankCode: state.selectedBankCode,
      accountNumber: state.accountNumber,
      amount: state.amount,
      note: state.note,
    );
  }

  void reset() {
    state = const TransferState();
  }
}

// Transfer Provider
final transferProvider = StateNotifierProvider<TransferNotifier, TransferState>(
  (ref) {
    final repository = ref.watch(transferRepositoryProvider);
    return TransferNotifier(repository);
  },
);
