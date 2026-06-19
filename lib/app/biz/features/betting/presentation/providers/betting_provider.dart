import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kashpay_pos/app/biz/core/services/device_pin.dart';
import '../../data/services/betting_service.dart';
import '../../data/models/requests/betting_fund_request.dart';
import '../../data/models/requests/validate_betting_request.dart';
import '../../data/models/responses/betting_response.dart';
import '../../data/models/responses/betting_provider_response.dart';
import '../../data/models/responses/validate_betting_response.dart';
import '../../../../core/network/dio_provider.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/services/location_service.dart';
import '../../../../core/network/api_error_handler.dart';
import '../../../../core/services/bill_fee_service.dart';
import '../../../../core/models/bill_fee_response.dart';
import '../../../airtime/presentation/providers/airtime_provider.dart'
    show billFeeServiceProvider;

class BettingState {
  final String? customerId;
  final BettingProvider? selectedProvider;
  final double? amount;
  final bool isLoading;
  final String? error;
  final List<BettingProvider> availableProviders;
  final bool isFetchingProviders;
  final ValidateBettingResponse? validatedCustomer;
  final bool isValidating;
  final BillFeeResponse? fee;
  final bool isFetchingFee;

  const BettingState({
    this.customerId,
    this.selectedProvider,
    this.amount,
    this.isLoading = false,
    this.error,
    this.availableProviders = const [],
    this.isFetchingProviders = false,
    this.validatedCustomer,
    this.isValidating = false,
    this.fee,
    this.isFetchingFee = false,
  });

  BettingState copyWith({
    String? customerId,
    BettingProvider? selectedProvider,
    double? amount,
    bool? isLoading,
    String? error,
    List<BettingProvider>? availableProviders,
    bool? isFetchingProviders,
    ValidateBettingResponse? validatedCustomer,
    bool? isValidating,
    BillFeeResponse? fee,
    bool? isFetchingFee,
  }) {
    return BettingState(
      customerId: customerId ?? this.customerId,
      selectedProvider: selectedProvider ?? this.selectedProvider,
      amount: amount ?? this.amount,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      availableProviders: availableProviders ?? this.availableProviders,
      isFetchingProviders: isFetchingProviders ?? this.isFetchingProviders,
      validatedCustomer: validatedCustomer ?? this.validatedCustomer,
      isValidating: isValidating ?? this.isValidating,
      fee: fee ?? this.fee,
      isFetchingFee: isFetchingFee ?? this.isFetchingFee,
    );
  }

  bool get isFormValid =>
      customerId != null &&
      customerId!.isNotEmpty &&
      selectedProvider != null &&
      amount != null &&
      amount! > 0 &&
      validatedCustomer != null;
}

class BettingNotifier extends StateNotifier<BettingState> {
  final BettingService _bettingService;
  final BillFeeService _billFeeService;

  BettingNotifier(this._bettingService, this._billFeeService)
    : super(const BettingState());

  void setCustomerId(String id) {
    state = state.copyWith(customerId: id, error: null);
    if (state.validatedCustomer != null &&
        state.validatedCustomer?.customerId != id) {
      state = state.copyWith(validatedCustomer: null);
    }
  }

  void setProvider(BettingProvider provider) {
    state = state.copyWith(
      selectedProvider: provider,
      validatedCustomer: null,
      error: null,
    );
  }

  void setAmount(double amount) {
    state = state.copyWith(amount: amount, error: null);
  }

  Future<void> fetchProviders() async {
    state = state.copyWith(isFetchingProviders: true, error: null);
    try {
      final response = await _bettingService.getBettingProviders();
      state = state.copyWith(
        availableProviders: response.providers,
        isFetchingProviders: false,
      );
    } catch (e) {
      state = state.copyWith(
        error: 'Failed to load betting providers',
        isFetchingProviders: false,
      );
    }
  }

  Future<void> validateCustomer() async {
    if (state.customerId == null || state.selectedProvider == null) {
      state = state.copyWith(error: 'User ID and provider required');
      return;
    }

    state = state.copyWith(isValidating: true, error: null);
    try {
      final request = ValidateBettingRequest(
        customerId: state.customerId!,
        provider: state.selectedProvider!.code,
      );
      final response = await _bettingService.validateBettingAccount(request);
      state = state.copyWith(validatedCustomer: response, isValidating: false);
    } catch (e) {
      state = state.copyWith(
        isValidating: false,
        error: ApiErrorHandler.getUserMessage(e),
        validatedCustomer: null,
      );
    }
  }

  Future<BettingResponse> fundBettingAccount(
    String? accountId, {
    required String pin,
  }) async {
    if (!state.isFormValid) {
      throw Exception('Please fill all required fields and validate user');
    }

    state = state.copyWith(isLoading: true, error: null);
    try {
      // PIN gate: device VAS endpoints don't verify the body PIN server-side.
      await verifyDeviceTransactionPin(pin);
      final locationService = LocationService();
      final location = await locationService.getCurrentLocation();

      final request = BettingFundRequest(
        customerId: state.customerId!,
        provider: state.selectedProvider!.code,
        amount: state.amount!,
        transactionPin: pin,
        latitude: location?.latitude,
        longitude: location?.longitude,
      );

      final response = await _bettingService.fundBettingAccount(
        request,
        accountId,
      );
      state = state.copyWith(isLoading: false);
      return response;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: ApiErrorHandler.getUserMessage(e));
      rethrow;
    }
  }

  /// Fetches the betting service fee for [amount].
  Future<void> fetchFee(double amount) async {
    state = state.copyWith(isFetchingFee: true);
    try {
      final result = await _billFeeService.calculateBillFee({
        'service_type': 'BETTING',
        'amount': amount,
      });
      state = state.copyWith(fee: result, isFetchingFee: false);
    } catch (_) {
      state = state.copyWith(
        fee: BillFeeResponse(
          serviceType: 'BETTING',
          amount: amount,
          fee: 0,
          total: amount,
          feeDescription: 'No service charge',
        ),
        isFetchingFee: false,
      );
    }
  }

  void reset() {
    state = const BettingState();
  }
}

final bettingServiceProvider = Provider<BettingService>((ref) {
  final dio = ref.watch(dioProvider);
  return BettingService(dio, baseUrl: AppConfig.baseUrl);
});

final bettingProvider =
    StateNotifierProvider.autoDispose<BettingNotifier, BettingState>((ref) {
      final service = ref.watch(bettingServiceProvider);
      final billFeeService = ref.watch(billFeeServiceProvider);
      return BettingNotifier(service, billFeeService);
    });
