import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kashpay_pos/app/biz/core/services/device_pin.dart';
import '../../data/services/airtime_service.dart';
import '../../data/models/requests/airtime_purchase_request.dart';
import '../../data/models/requests/add_beneficiary_request.dart';
import '../../data/models/responses/airtime_purchase_response.dart';
import '../../data/models/responses/airtime_beneficiary_response.dart';
import '../../data/models/responses/airtime_transaction_response.dart';
import '../../../../core/network/dio_provider.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/services/location_service.dart';
import '../../../../core/services/bill_fee_service.dart';
import '../../../../core/models/bill_fee_response.dart';

class AirtimeState {
  final String? phoneNumber;
  final String? providerId;
  final double? amount;
  final bool isLoading;
  final String? error;
  final List<AirtimeBeneficiaryResponse> beneficiaries;
  final List<AirtimeTransactionResponse> recentTransactions;
  final bool isFetchingBeneficiaries;
  final bool isFetchingRecent;
  final BillFeeResponse? fee;
  final bool isFetchingFee;

  const AirtimeState({
    this.phoneNumber,
    this.providerId,
    this.amount,
    this.isLoading = false,
    this.error,
    this.beneficiaries = const [],
    this.recentTransactions = const [],
    this.isFetchingBeneficiaries = false,
    this.isFetchingRecent = false,
    this.fee,
    this.isFetchingFee = false,
  });

  AirtimeState copyWith({
    String? phoneNumber,
    String? providerId,
    double? amount,
    bool? isLoading,
    String? error,
    List<AirtimeBeneficiaryResponse>? beneficiaries,
    List<AirtimeTransactionResponse>? recentTransactions,
    bool? isFetchingBeneficiaries,
    bool? isFetchingRecent,
    BillFeeResponse? fee,
    bool? isFetchingFee,
  }) {
    return AirtimeState(
      phoneNumber: phoneNumber ?? this.phoneNumber,
      providerId: providerId ?? this.providerId,
      amount: amount ?? this.amount,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      beneficiaries: beneficiaries ?? this.beneficiaries,
      recentTransactions: recentTransactions ?? this.recentTransactions,
      isFetchingBeneficiaries:
          isFetchingBeneficiaries ?? this.isFetchingBeneficiaries,
      isFetchingRecent: isFetchingRecent ?? this.isFetchingRecent,
      fee: fee ?? this.fee,
      isFetchingFee: isFetchingFee ?? this.isFetchingFee,
    );
  }

  static const double minAmount = 50.0;

  bool get isFormValid =>
      phoneNumber != null &&
      phoneNumber!.length >= 11 &&
      providerId != null &&
      amount != null &&
      amount! >= minAmount;
}

class AirtimeNotifier extends StateNotifier<AirtimeState> {
  final AirtimeService _airtimeService;
  final BillFeeService _billFeeService;

  AirtimeNotifier(this._airtimeService, this._billFeeService)
    : super(const AirtimeState());

  void setPhoneNumber(String number) {
    // Network provider detection logic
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

    state = state.copyWith(
      phoneNumber: number,
      providerId: detectedProvider ?? state.providerId,
      error: null,
    );
  }

  void setProvider(String providerId) {
    state = state.copyWith(providerId: providerId, error: null);
  }

  void setAmount(double amount) {
    state = state.copyWith(amount: amount, error: null);
  }

  /// Fetches the service fee for airtime based on [amount].
  /// Call this when the user lands on the confirmation screen.
  Future<void> fetchFee(double amount) async {
    state = state.copyWith(isFetchingFee: true);
    try {
      final result = await _billFeeService.calculateBillFee({
        'service_type': 'AIRTIME',
        'amount': amount,
      });
      state = state.copyWith(fee: result, isFetchingFee: false);
    } catch (_) {
      // Non-fatal: if fee lookup fails, show zero
      state = state.copyWith(
        fee: BillFeeResponse(
          serviceType: 'AIRTIME',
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
    state = const AirtimeState();
  }

  void clearError() {
    state = state.copyWith(error: null);
  }

  // Fill form from beneficiary
  void fillFromBeneficiary(AirtimeBeneficiaryResponse beneficiary) {
    state = state.copyWith(
      phoneNumber: beneficiary.recipient,
      providerId: beneficiary.provider,
      error: null,
    );
  }

  // Fill form from recent transaction
  void fillFromRecent(AirtimeTransactionResponse transaction) {
    state = state.copyWith(
      phoneNumber: transaction.recipient,
      providerId: transaction.provider,
      amount: transaction.amount,
      error: null,
    );
  }

  Future<void> fetchBeneficiaries() async {
    state = state.copyWith(isFetchingBeneficiaries: true, error: null);
    try {
      final response = await _airtimeService.getBeneficiaries(limit: 10);

      state = state.copyWith(
        beneficiaries: response.beneficiaries,
        isFetchingBeneficiaries: false,
      );
    } catch (e) {
      state = state.copyWith(
        error: 'Failed to load beneficiaries: $e',
        isFetchingBeneficiaries: false,
      );
    }
  }

  Future<void> fetchRecentTransactions() async {
    state = state.copyWith(isFetchingRecent: true, error: null);
    try {
      final response = await _airtimeService.getRecentTransactions(limit: 10);
      state = state.copyWith(
        recentTransactions: response.transactions,
        isFetchingRecent: false,
      );
    } catch (e) {
      state = state.copyWith(
        error: 'Failed to load recent transactions: $e',
        isFetchingRecent: false,
      );
    }
  }

  Future<AirtimePurchaseResponse> purchaseAirtime(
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
      // Capture location (optional, won't fail if unavailable)
      final locationService = LocationService();
      final location = await locationService.getCurrentLocation();

      final request = AirtimePurchaseRequest(
        phoneNumber: state.phoneNumber!,
        networkProvider: state.providerId!,
        amount: state.amount!,
        transactionPin: pin,
        latitude: location?.latitude,
        longitude: location?.longitude,
      );

      final response = await _airtimeService.purchaseAirtime(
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
    if (state.phoneNumber == null || state.providerId == null) {
      throw Exception('Phone number and provider required');
    }

    try {
      final request = AddBeneficiaryRequest(
        serviceType: 'airtime',
        recipient: state.phoneNumber!,
        provider: state.providerId!,
        nickname: nickname,
      );

      await _airtimeService.addBeneficiary(request);
      // Refresh beneficiaries list
      await fetchBeneficiaries();
    } catch (e) {
      state = state.copyWith(error: 'Failed to save beneficiary: $e');
      rethrow;
    }
  }

  Future<void> deleteBeneficiary(String id) async {
    try {
      await _airtimeService.deleteBeneficiary(id);
      // Refresh beneficiaries list
      await fetchBeneficiaries();
    } catch (e) {
      state = state.copyWith(error: 'Failed to delete beneficiary: $e');
      rethrow;
    }
  }
}

// Provider for the AirtimeService
final airtimeServiceProvider = Provider<AirtimeService>((ref) {
  final dio = ref.watch(dioProvider);
  return AirtimeService(dio, baseUrl: AppConfig.baseUrl);
});

final billFeeServiceProvider = Provider<BillFeeService>((ref) {
  final dio = ref.watch(dioProvider);
  return BillFeeService(dio, baseUrl: AppConfig.baseUrl);
});

// Provider for the AirtimeNotifier
final airtimeProvider = StateNotifierProvider<AirtimeNotifier, AirtimeState>((
  ref,
) {
  final airtimeService = ref.watch(airtimeServiceProvider);
  final billFeeService = ref.watch(billFeeServiceProvider);
  return AirtimeNotifier(airtimeService, billFeeService);
});
