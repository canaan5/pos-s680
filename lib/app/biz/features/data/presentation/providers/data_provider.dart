import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kashpay_pos/app/biz/core/services/device_pin.dart';
import '../../data/services/data_service.dart';
import '../../data/models/requests/data_purchase_request.dart';
import '../../data/models/requests/add_beneficiary_request.dart';
import '../../data/models/responses/data_purchase_response.dart';
import '../../data/models/responses/data_beneficiary_response.dart';

import '../../data/models/data_plan.dart';
import '../../../../core/network/dio_provider.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/services/location_service.dart';
import '../../../../core/services/bill_fee_service.dart';
import '../../../../core/models/bill_fee_response.dart';
import '../../../airtime/presentation/providers/airtime_provider.dart'
    show billFeeServiceProvider;

class DataState {
  final String? phoneNumber;
  final String? providerId;
  final DataPlan? selectedPlan;
  final bool isLoading;
  final String? error;
  final List<DataBeneficiaryResponse> beneficiaries;
  final List<DataPurchaseResponse>
  recentTransactions; // Using purchase response as transaction model
  final List<DataPlan> availablePlans;
  final bool isFetchingBeneficiaries;
  final bool isFetchingRecent;
  final bool isFetchingPlans;
  final BillFeeResponse? fee;
  final bool isFetchingFee;

  const DataState({
    this.phoneNumber,
    this.providerId,
    this.selectedPlan,
    this.isLoading = false,
    this.error,
    this.beneficiaries = const [],
    this.recentTransactions = const [],
    this.availablePlans = const [],
    this.isFetchingBeneficiaries = false,
    this.isFetchingRecent = false,
    this.isFetchingPlans = false,
    this.fee,
    this.isFetchingFee = false,
  });

  DataState copyWith({
    String? phoneNumber,
    String? providerId,
    DataPlan? selectedPlan,
    bool clearSelectedPlan = false,
    bool? isLoading,
    String? error,
    List<DataBeneficiaryResponse>? beneficiaries,
    List<DataPurchaseResponse>? recentTransactions,
    List<DataPlan>? availablePlans,
    bool? isFetchingBeneficiaries,
    bool? isFetchingRecent,
    bool? isFetchingPlans,
    BillFeeResponse? fee,
    bool? isFetchingFee,
  }) {
    return DataState(
      phoneNumber: phoneNumber ?? this.phoneNumber,
      providerId: providerId ?? this.providerId,
      selectedPlan: clearSelectedPlan
          ? null
          : (selectedPlan ?? this.selectedPlan),
      isLoading: isLoading ?? this.isLoading,
      error: error,
      beneficiaries: beneficiaries ?? this.beneficiaries,
      recentTransactions: recentTransactions ?? this.recentTransactions,
      availablePlans: availablePlans ?? this.availablePlans,
      isFetchingBeneficiaries:
          isFetchingBeneficiaries ?? this.isFetchingBeneficiaries,
      isFetchingRecent: isFetchingRecent ?? this.isFetchingRecent,
      isFetchingPlans: isFetchingPlans ?? this.isFetchingPlans,
      fee: fee ?? this.fee,
      isFetchingFee: isFetchingFee ?? this.isFetchingFee,
    );
  }

  bool get isFormValid =>
      phoneNumber != null &&
      phoneNumber!.length >= 11 &&
      providerId != null &&
      selectedPlan != null;

  double get amount => selectedPlan?.amount ?? 0;
}

class DataNotifier extends StateNotifier<DataState> {
  final DataService _dataService;
  final BillFeeService _billFeeService;

  DataNotifier(this._dataService, this._billFeeService)
    : super(const DataState());

  void setPhoneNumber(String number) {
    // Basic formatting or validation can happen here
    state = state.copyWith(phoneNumber: number, error: null);

    // Auto-detect provider if needed (same logic as Airtime)
    _detectProvider(number);
  }

  void _detectProvider(String number) {
    if (state.providerId != null) return; // Don't override if manually selected

    String? detectedProvider;
    if (number.startsWith('0803') ||
        number.startsWith('0806') ||
        number.startsWith('0810') ||
        number.startsWith('0813') ||
        number.startsWith('0814') ||
        number.startsWith('0816') ||
        number.startsWith('0903') ||
        number.startsWith('0906') ||
        number.startsWith('0913')) {
      detectedProvider = 'MTN';
    } else if (number.startsWith('0805') ||
        number.startsWith('0807') ||
        number.startsWith('0811') ||
        number.startsWith('0815') ||
        number.startsWith('0905')) {
      detectedProvider = 'GLO';
    } else if (number.startsWith('0809') ||
        number.startsWith('0818') ||
        number.startsWith('0817') ||
        number.startsWith('0908') ||
        number.startsWith('0909')) {
      detectedProvider = '9MOBILE';
    } else if (number.startsWith('0802') ||
        number.startsWith('0808') ||
        number.startsWith('0812') ||
        number.startsWith('0901') ||
        number.startsWith('0902') ||
        number.startsWith('0904') ||
        number.startsWith('0907') ||
        number.startsWith('0912')) {
      detectedProvider = 'AIRTEL';
    }

    if (detectedProvider != null) {
      setProvider(detectedProvider);
    }
  }

  void setProvider(String providerId) {
    if (state.providerId != providerId) {
      state = state.copyWith(
        providerId: providerId,
        clearSelectedPlan: true,
        availablePlans: [],
        error: null,
      );
      fetchPlans(providerId);
    }
  }

  void setPlan(DataPlan plan) {
    state = state.copyWith(selectedPlan: plan, error: null);
  }

  Future<void> fetchPlans(String provider) async {
    state = state.copyWith(isFetchingPlans: true, error: null);
    try {
      final response = await _dataService.getPlans(provider);
      state = state.copyWith(
        availablePlans: response.plans,
        isFetchingPlans: false,
      );
    } catch (e) {
      state = state.copyWith(
        error: 'Failed to load plans: $e',
        isFetchingPlans: false,
      );
    }
  }

  /// Fetches the data service fee for [amount].
  Future<void> fetchFee(double amount) async {
    state = state.copyWith(isFetchingFee: true);
    try {
      final result = await _billFeeService.calculateBillFee({
        'service_type': 'DATA',
        'amount': amount,
      });
      state = state.copyWith(fee: result, isFetchingFee: false);
    } catch (_) {
      state = state.copyWith(
        fee: BillFeeResponse(
          serviceType: 'DATA',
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
    state = const DataState();
  }

  // Fill form from beneficiary
  void fillFromBeneficiary(DataBeneficiaryResponse beneficiary) {
    state = state.copyWith(
      phoneNumber: beneficiary.recipient,
      providerId: beneficiary.provider,
      clearSelectedPlan: true,
      error: null,
    );
    fetchPlans(beneficiary.provider);
  }

  // Fill form from recent transaction
  void fillFromRecent(DataPurchaseResponse transaction) {
    // Ideally we'd match the plan ID or name
    state = state.copyWith(
      phoneNumber: transaction.recipient,
      providerId: transaction.provider,
      // selectedPlan: ... find plan matching amount/name
      error: null,
    );
    if (transaction.provider != null) {
      fetchPlans(transaction.provider!);
    }
  }

  Future<void> fetchBeneficiaries() async {
    state = state.copyWith(isFetchingBeneficiaries: true, error: null);
    try {
      final response = await _dataService.getBeneficiaries(limit: 10);
      state = state.copyWith(
        beneficiaries: response.beneficiaries,
        isFetchingBeneficiaries: false,
      );
    } catch (e) {
      // Log error but don't show to user as this is optional
      debugPrint('Failed to load beneficiaries: $e');
      state = state.copyWith(
        isFetchingBeneficiaries: false,
        // error: 'Failed to load beneficiaries: $e', // checking for 404
      );
    }
  }

  Future<void> fetchRecentTransactions() async {
    state = state.copyWith(isFetchingRecent: true, error: null);
    try {
      final response = await _dataService.getRecentTransactions(limit: 10);
      // The API returns DataTransactionsListResponse, which contains List<DataPurchaseResponse>
      // We map this to our state's recentTransactions
      state = state.copyWith(
        recentTransactions: response.transactions,
        isFetchingRecent: false,
      );
    } catch (e) {
      // Log error but don't show to user as this is optional
      debugPrint('Failed to load recent transactions: $e');
      state = state.copyWith(
        isFetchingRecent: false,
        // error: 'Failed to load recent transactions: $e',
      );
    }
  }

  Future<DataPurchaseResponse> purchaseData(
    String? accountId, {
    required String pin,
  }) async {
    if (!state.isFormValid) {
      throw Exception('Please fill all required fields');
    }

    state = state.copyWith(isLoading: true, error: null);
    try {
      // PIN gate: device VAS endpoints don't verify the body PIN server-side.
      await verifyDeviceTransactionPin(pin);
      final locationService = LocationService();
      final location = await locationService.getCurrentLocation();

      final request = DataPurchaseRequest(
        phoneNumber: state.phoneNumber!,
        networkProvider: state.providerId!,
        tariffId: state.selectedPlan!.id,
        amount: state.selectedPlan!.amount,
        transactionPin: pin,
        latitude: location?.latitude,
        longitude: location?.longitude,
      );

      final response = await _dataService.purchaseData(request, accountId);
      state = state.copyWith(isLoading: false);
      return response;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: 'Purchase failed: $e');
      rethrow;
    }
  }

  Future<void> saveBeneficiary({String? nickname}) async {
    if (state.phoneNumber == null || state.providerId == null) {
      throw Exception('Phone number and provider required');
    }

    try {
      final request = AddBeneficiaryRequest(
        serviceType: 'data',
        recipient: state.phoneNumber!,
        provider: state.providerId!,
        nickname: nickname,
      );

      await _dataService.addBeneficiary(request);
      await fetchBeneficiaries();
    } catch (e) {
      state = state.copyWith(error: 'Failed to save beneficiary: $e');
      rethrow;
    }
  }
}

final dataServiceProvider = Provider<DataService>((ref) {
  final dio = ref.watch(dioProvider);
  return DataService(dio, baseUrl: AppConfig.baseUrl);
});

final dataProvider = StateNotifierProvider.autoDispose<DataNotifier, DataState>(
  (ref) {
    final dataService = ref.watch(dataServiceProvider);
    final billFeeService = ref.watch(billFeeServiceProvider);
    return DataNotifier(dataService, billFeeService);
  },
);
