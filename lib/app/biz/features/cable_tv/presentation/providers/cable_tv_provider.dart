import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kashpay_pos/app/biz/core/services/device_pin.dart';
import 'package:uuid/uuid.dart';
import '../../data/services/cable_tv_service.dart';
import '../../data/models/requests/tv_purchase_request.dart';
import '../../data/models/requests/validate_smart_card_request.dart';
import '../../../data/data/models/requests/add_beneficiary_request.dart';
import '../../data/models/responses/tv_purchase_response.dart';
import '../../data/models/responses/tv_beneficiary_response.dart';
import '../../data/models/responses/validate_smart_card_response.dart';
import '../../data/models/tv_bouquet.dart';
import '../../../../core/network/dio_provider.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/services/location_service.dart';
import '../../../../core/services/bill_fee_service.dart';
import '../../../../core/models/bill_fee_response.dart';
import '../../../airtime/presentation/providers/airtime_provider.dart'
    show billFeeServiceProvider;

class CableTVState {
  final String? smartCardNumber;
  final String? providerId;
  final TVBouquet? selectedBouquet;
  final bool isLoading;
  final String? error;
  final List<TVBeneficiaryResponse> beneficiaries;
  final List<TVPurchaseResponse> recentTransactions;
  final List<TVBouquet> availableBouquets;
  final bool isFetchingBeneficiaries;
  final bool isFetchingRecent;
  final bool isFetchingBouquets;
  final ValidateSmartCardResponse? validatedSmartCard;
  final bool isValidating;
  final BillFeeResponse? fee;
  final bool isFetchingFee;

  const CableTVState({
    this.smartCardNumber,
    this.providerId,
    this.selectedBouquet,
    this.isLoading = false,
    this.error,
    this.beneficiaries = const [],
    this.recentTransactions = const [],
    this.availableBouquets = const [],
    this.isFetchingBeneficiaries = false,
    this.isFetchingRecent = false,
    this.isFetchingBouquets = false,
    this.validatedSmartCard,
    this.isValidating = false,
    this.fee,
    this.isFetchingFee = false,
  });

  CableTVState copyWith({
    String? smartCardNumber,
    String? providerId,
    TVBouquet? selectedBouquet,
    bool? isLoading,
    String? error,
    List<TVBeneficiaryResponse>? beneficiaries,
    List<TVPurchaseResponse>? recentTransactions,
    List<TVBouquet>? availableBouquets,
    bool? isFetchingBeneficiaries,
    bool? isFetchingRecent,
    bool? isFetchingBouquets,
    ValidateSmartCardResponse? validatedSmartCard,
    bool? isValidating,
    BillFeeResponse? fee,
    bool? isFetchingFee,
  }) {
    return CableTVState(
      smartCardNumber: smartCardNumber ?? this.smartCardNumber,
      providerId: providerId ?? this.providerId,
      selectedBouquet: selectedBouquet ?? this.selectedBouquet,
      isLoading: isLoading ?? this.isLoading,
      error: error, // explicit null clears error
      beneficiaries: beneficiaries ?? this.beneficiaries,
      recentTransactions: recentTransactions ?? this.recentTransactions,
      availableBouquets: availableBouquets ?? this.availableBouquets,
      isFetchingBeneficiaries:
          isFetchingBeneficiaries ?? this.isFetchingBeneficiaries,
      isFetchingRecent: isFetchingRecent ?? this.isFetchingRecent,
      isFetchingBouquets: isFetchingBouquets ?? this.isFetchingBouquets,
      validatedSmartCard: validatedSmartCard ?? this.validatedSmartCard,
      isValidating: isValidating ?? this.isValidating,
      fee: fee ?? this.fee,
      isFetchingFee: isFetchingFee ?? this.isFetchingFee,
    );
  }

  bool get isFormValid =>
      smartCardNumber != null &&
      smartCardNumber!.length >= 10 &&
      providerId != null &&
      selectedBouquet != null &&
      validatedSmartCard != null; // Ensure detailed validation before purchase

  double get amount => selectedBouquet?.amount ?? 0;
}

class CableTVNotifier extends StateNotifier<CableTVState> {
  final CableTVService _cableTVService;
  final BillFeeService _billFeeService;

  CableTVNotifier(this._cableTVService, this._billFeeService)
    : super(const CableTVState());

  void setSmartCardNumber(String number) {
    state = state.copyWith(smartCardNumber: number, error: null);
    // Reset validation if number changes significantly?
    // Usually we want to force re-validation if user types headers
    if (state.validatedSmartCard != null &&
        state.validatedSmartCard?.customerName !=
            null && // Assuming field name exists
        state.smartCardNumber != number) {
      state = state.copyWith(validatedSmartCard: null);
    }
  }

  void setProvider(String providerId) {
    if (state.providerId != providerId) {
      state = state.copyWith(
        providerId: providerId,
        selectedBouquet: null,
        availableBouquets: [],
        validatedSmartCard: null, // Reset validation on provider change
        error: null,
      );
      fetchBouquets(providerId);
    }
  }

  void setBouquet(TVBouquet bouquet) {
    state = state.copyWith(selectedBouquet: bouquet, error: null);
    // Auto-validate if smart card number is present
    if (state.smartCardNumber != null && state.validatedSmartCard == null) {
      validateSmartCard();
    }
  }

  Future<void> fetchBouquets(String provider) async {
    state = state.copyWith(isFetchingBouquets: true, error: null);
    try {
      final response = await _cableTVService.getBouquets(
        provider.toLowerCase(),
      );
      state = state.copyWith(
        availableBouquets: response.bouquets,
        isFetchingBouquets: false,
      );
    } catch (e) {
      state = state.copyWith(
        error: 'Failed to load bouquets: $e',
        isFetchingBouquets: false,
      );
    }
  }

  Future<void> validateSmartCard() async {
    if (state.smartCardNumber == null || state.providerId == null) {
      state = state.copyWith(error: 'Smart card number and provider required');
      return;
    }

    state = state.copyWith(isValidating: true, error: null);
    try {
      final request = ValidateSmartCardRequest(
        smartCardNumber: state.smartCardNumber!,
        provider: state.providerId!,
      );
      final response = await _cableTVService.validateSmartCard(request);
      state = state.copyWith(validatedSmartCard: response, isValidating: false);
    } catch (e) {
      state = state.copyWith(
        isValidating: false,
        error: 'Validation failed: $e',
        validatedSmartCard: null,
      );
    }
  }

  /// Fetches the cable TV service fee for [amount].
  Future<void> fetchFee(double amount) async {
    state = state.copyWith(isFetchingFee: true);
    try {
      final result = await _billFeeService.calculateBillFee({
        'service_type': 'TV',
        'amount': amount,
      });
      state = state.copyWith(fee: result, isFetchingFee: false);
    } catch (_) {
      state = state.copyWith(
        fee: BillFeeResponse(
          serviceType: 'TV',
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
    state = const CableTVState();
  }

  void fillFromBeneficiary(TVBeneficiaryResponse beneficiary) {
    state = state.copyWith(
      smartCardNumber: beneficiary.recipient,
      providerId: beneficiary.provider,
      selectedBouquet: null,
      validatedSmartCard: null, // Should re-validate
      error: null,
    );
    fetchBouquets(beneficiary.provider);
    // Optionally auto-validate
    validateSmartCard();
  }

  void fillFromRecent(TVPurchaseResponse transaction) {
    state = state.copyWith(
      smartCardNumber: transaction.smartCardNumber ?? transaction.recipient,
      providerId: transaction.provider,
      error: null,
    );
    if (transaction.provider != null) {
      fetchBouquets(transaction.provider!);
    }
    // Optionally auto-validate
    validateSmartCard();
    // Try to find matching bouquet if possible, but tedious without ID
  }

  Future<void> fetchBeneficiaries() async {
    state = state.copyWith(isFetchingBeneficiaries: true, error: null);
    try {
      final response = await _cableTVService.getBeneficiaries(limit: 10);
      state = state.copyWith(
        beneficiaries: response.beneficiaries,
        isFetchingBeneficiaries: false,
      );
    } catch (e) {
      debugPrint('Failed to load beneficiaries: $e');
      state = state.copyWith(isFetchingBeneficiaries: false);
    }
  }

  Future<void> fetchRecentTransactions() async {
    state = state.copyWith(isFetchingRecent: true, error: null);
    try {
      final response = await _cableTVService.getRecentTransactions(limit: 10);
      state = state.copyWith(
        recentTransactions: response.transactions,
        isFetchingRecent: false,
      );
    } catch (e) {
      debugPrint('Failed to load recent transactions: $e');
      state = state.copyWith(isFetchingRecent: false);
    }
  }

  Future<TVPurchaseResponse> purchaseSubscription(
    String? accountId, {
    required String pin,
  }) async {
    if (!state.isFormValid) {
      throw Exception(
        'Please fill all required fields and validate smart card',
      );
    }

    state = state.copyWith(isLoading: true, error: null);
    try {
      // PIN gate: device VAS endpoints don't verify the body PIN server-side.
      await verifyDeviceTransactionPin(pin);
      final locationService = LocationService();
      final location = await locationService.getCurrentLocation();

      final uuid = const Uuid();
      final requestId = uuid.v4();
      final customerReference = 'TV-${uuid.v4().substring(0, 8)}';

      final request = TVPurchaseRequest(
        smartCardNumber: state.smartCardNumber!,
        provider: state.providerId!.toLowerCase(),
        bouquetProductKey: state.selectedBouquet!.code,
        requestId: requestId,
        customerReference: customerReference,
        transactionPin: pin,
        latitude: location?.latitude,
        longitude: location?.longitude,
      );

      final response = await _cableTVService.purchaseSubscription(
        request,
        accountId,
      );
      state = state.copyWith(isLoading: false);
      return response;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: 'Purchase failed: $e');
      rethrow;
    }
  }

  Future<void> saveBeneficiary({String? nickname}) async {
    if (state.smartCardNumber == null || state.providerId == null) {
      throw Exception('Smart card number and provider required');
    }

    try {
      final request = AddBeneficiaryRequest(
        serviceType:
            'TV', // Or CABLE_TV, assuming TV based on list request default
        recipient: state.smartCardNumber!,
        provider: state.providerId!.toLowerCase(),
        nickname: nickname,
      );

      await _cableTVService.addBeneficiary(request);
      await fetchBeneficiaries();
    } catch (e) {
      state = state.copyWith(error: 'Failed to save beneficiary: $e');
      rethrow;
    }
  }
}

final cableTVServiceProvider = Provider<CableTVService>((ref) {
  final dio = ref.watch(dioProvider);
  return CableTVService(dio, baseUrl: AppConfig.baseUrl);
});

final cableTVNotifierProvider =
    StateNotifierProvider.autoDispose<CableTVNotifier, CableTVState>((ref) {
      final service = ref.watch(cableTVServiceProvider);
      final billFeeService = ref.watch(billFeeServiceProvider);
      return CableTVNotifier(service, billFeeService);
    });
