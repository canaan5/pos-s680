import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kashpay_pos/app/biz/core/services/device_pin.dart';
import '../../data/services/electricity_service.dart';
import '../../data/models/requests/electricity_purchase_request.dart';
import '../../data/models/requests/validate_meter_request.dart';
import '../../data/models/responses/electricity_purchase_response.dart';
import '../../data/models/responses/electricity_provider_response.dart';
import '../../data/models/responses/validate_meter_response.dart';
import '../../../../core/network/api_error_handler.dart';
import '../../../../core/network/dio_provider.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/services/location_service.dart';
import '../../../../core/models/location_data.dart';
import '../../../../core/services/bill_fee_service.dart';
import '../../../../core/models/bill_fee_response.dart';
import '../../../airtime/presentation/providers/airtime_provider.dart'
    show billFeeServiceProvider;

class ElectricityState {
  final String? meterNumber;
  final ElectricityProvider? selectedProvider;
  final String meterType; // 'prepaid' or 'postpaid'
  final double? amount;
  final bool isLoading;
  final String? error;
  final List<ElectricityProvider> availableProviders;
  final bool isFetchingProviders;
  final ValidateMeterResponse? validatedMeter;
  final bool isValidating;
  final BillFeeResponse? fee;
  final bool isFetchingFee;

  const ElectricityState({
    this.meterNumber,
    this.selectedProvider,
    this.meterType = 'prepaid',
    this.amount,
    this.isLoading = false,
    this.error,
    this.availableProviders = const [],
    this.isFetchingProviders = false,
    this.validatedMeter,
    this.isValidating = false,
    this.fee,
    this.isFetchingFee = false,
  });

  ElectricityState copyWith({
    String? meterNumber,
    ElectricityProvider? selectedProvider,
    String? meterType,
    double? amount,
    bool? isLoading,
    String? error,
    List<ElectricityProvider>? availableProviders,
    bool? isFetchingProviders,
    ValidateMeterResponse? validatedMeter,
    bool? isValidating,
    BillFeeResponse? fee,
    bool? isFetchingFee,
  }) {
    return ElectricityState(
      meterNumber: meterNumber ?? this.meterNumber,
      selectedProvider: selectedProvider ?? this.selectedProvider,
      meterType: meterType ?? this.meterType,
      amount: amount ?? this.amount,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      availableProviders: availableProviders ?? this.availableProviders,
      isFetchingProviders: isFetchingProviders ?? this.isFetchingProviders,
      validatedMeter: validatedMeter ?? this.validatedMeter,
      isValidating: isValidating ?? this.isValidating,
      fee: fee ?? this.fee,
      isFetchingFee: isFetchingFee ?? this.isFetchingFee,
    );
  }

  bool get isFormValid =>
      meterNumber != null &&
      meterNumber!.length >= 10 &&
      selectedProvider != null &&
      amount != null &&
      amount! > 0 &&
      validatedMeter != null;
}

class ElectricityNotifier extends StateNotifier<ElectricityState> {
  final ElectricityService _electricityService;
  final BillFeeService _billFeeService;

  ElectricityNotifier(this._electricityService, this._billFeeService)
    : super(const ElectricityState());

  void setMeterNumber(String number) {
    state = state.copyWith(meterNumber: number, error: null);
    if (state.validatedMeter != null &&
        state.validatedMeter?.meterNumber != number) {
      state = state.copyWith(validatedMeter: null);
    }
  }

  void setProvider(ElectricityProvider provider) {
    state = state.copyWith(
      selectedProvider: provider,
      validatedMeter: null,
      error: null,
    );
  }

  void setMeterType(String type) {
    state = state.copyWith(meterType: type, error: null);
  }

  void setAmount(double amount) {
    state = state.copyWith(amount: amount, error: null);
  }

  Future<void> fetchProviders() async {
    state = state.copyWith(isFetchingProviders: true, error: null);
    try {
      final response = await _electricityService.getElectricityProviders();
      state = state.copyWith(
        availableProviders: response.providers,
        isFetchingProviders: false,
      );
    } catch (e) {
      state = state.copyWith(
        error: 'Failed to load electricity providers',
        isFetchingProviders: false,
      );
    }
  }

  Future<void> validateMeter() async {
    if (state.meterNumber == null || state.selectedProvider == null) {
      state = state.copyWith(error: 'Meter number and provider required');
      return;
    }

    state = state.copyWith(isValidating: true, error: null);
    try {
      final request = ValidateMeterRequest(
        meterNumber: state.meterNumber!,
        provider: state.selectedProvider!.code,
        meterType: state.meterType.toUpperCase(),
      );
      final response = await _electricityService.validateMeter(request);
      state = state.copyWith(validatedMeter: response, isValidating: false);
    } catch (e) {
      state = state.copyWith(
        isValidating: false,
        error: ApiErrorHandler.getUserMessage(e),
        validatedMeter: null,
      );
    }
  }

  Future<ElectricityPurchaseResponse> purchaseElectricity(
    String? accountId, {
    required String pin,
  }) async {
    if (!state.isFormValid) {
      throw Exception('Please fill all required fields and validate meter');
    }

    state = state.copyWith(isLoading: true, error: null);
    try {
      // PIN gate: device VAS endpoints don't verify the body PIN server-side.
      await verifyDeviceTransactionPin(pin);
      final locationService = LocationService();

      // Try to get location with a retry
      LocationData? location = await locationService.getCurrentLocation();
      if (location == null) {
        // Retry once after a short delay
        await Future.delayed(const Duration(seconds: 1));
        location = await locationService.getCurrentLocation();
      }

      final request = ElectricityPurchaseRequest(
        meterNumber: state.meterNumber!,
        provider: state.selectedProvider!.code,
        amount: state.amount!,
        meterType: state.meterType,
        transactionPin: pin,
        latitude: location?.latitude,
        longitude: location?.longitude,
      );

      final response = await _electricityService.purchaseElectricity(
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

  /// Fetches the electricity service fee for [amount].
  /// Call this on the confirmation step before purchase.
  Future<void> fetchFee(double amount) async {
    state = state.copyWith(isFetchingFee: true);
    try {
      final result = await _billFeeService.calculateBillFee({
        'service_type': 'ELECTRICITY',
        'amount': amount,
      });
      state = state.copyWith(fee: result, isFetchingFee: false);
    } catch (_) {
      state = state.copyWith(
        fee: BillFeeResponse(
          serviceType: 'ELECTRICITY',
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
    state = const ElectricityState();
  }
}

final electricityServiceProvider = Provider<ElectricityService>((ref) {
  final dio = ref.watch(dioProvider);
  return ElectricityService(dio, baseUrl: AppConfig.baseUrl);
});

final electricityProvider =
    StateNotifierProvider.autoDispose<ElectricityNotifier, ElectricityState>((
      ref,
    ) {
      final service = ref.watch(electricityServiceProvider);
      final billFeeService = ref.watch(billFeeServiceProvider);
      return ElectricityNotifier(service, billFeeService);
    });
