import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:geolocator/geolocator.dart';
import 'package:kashpay_pos/app/model/fee.dart';
import 'package:kashpay_pos/app/model/payment.dart';


final paymentProvider = StateNotifierProvider<PaymentProvider, PaymentModel>((ref) => PaymentProvider(PaymentModel()));

class PaymentProvider extends StateNotifier<PaymentModel> {
  PaymentProvider(PaymentModel? initialLoading) : super(initialLoading ?? PaymentModel());


  void onPayment(PaymentModel value) {
    state = value;
  }

  void onPackage(Map<String, dynamic> value) {
    state = state.copyWith(
      package: value,
      amount: value["price"] == null ? 0 : value["price"].toDouble()
    );
  }

  void onService(String serv, String slug) {
    state = state.copyWith(
      service: serv,
      serviceId: slug
    );
  }

  void onProvider(String value) {
    state = state.copyWith(
      provider: value,
    );
  }

  void onProviderLogo(String value) {
    state = state.copyWith(
      providerLogo: value,
    );
  }


  void onRecipient(String value) {
    state = state.copyWith(
      recipient: value,
    );
  }

  void onType(String value) {
    state = state.copyWith(
      type: value,
    );
  }

  void onAmount(double value) {
    state = state.copyWith(
      amount: value,
    );
  }

  void onCode(String value) {
    state = state.copyWith(
      code: value,
    );
  }

  void onPhone(String value) {
    state = state.copyWith(
      phone: value,
    );
  }

  void onName(String value) {
    state = state.copyWith(
      name: value,
    );
  }

  void onAddress(String value) {
    state = state.copyWith(
      address: value,
    );
  }

  // void onLocation(Position position) {
  //   state = state.copyWith(
  //     latitude: position.latitude.toString(),
  //     longitude: position.longitude.toString(),
  //   );
  // }

  void onAccountNumber(String value) {
    state = state.copyWith(
      accountNumber: value,
    );
  }

  void onAccountName(String value) {
    state = state.copyWith(
      accountName: value,
    );
  }

  void onNarration(String value) {
    state = state.copyWith(
      narration: value,
    );
  }

  void onBankName(String value) {
    state = state.copyWith(
      bank: value,
    );
  }

  void onBankCode(String value) {
    state = state.copyWith(
      bankCode: value,
    );
  }

  void onSaveBeneficiary(bool value) {
    state = state.copyWith(
      saveBeneficiary: value,
      
    );
  }

  void onFee(num value) {
    state = state.copyWith(
      fee: value,
    );
  }

  void onAccountValidated(Map<String, dynamic> data) {
    state = state.copyWith(
      accountName: data['account_name'],
      paymentData: data['payment_data']
    );
  }

  void onPaymentData(dynamic data) {
    state = state.copyWith(
      paymentData: data
    );
  }

  void onFees(List data) {

    List<FeeModel> fees = [];
    for (var fee in data) {
      fees.add(FeeModel.fromJson(fee));
    }

    state = state.copyWith(
      fees: fees
    );
  }

  void onFeeSetup() {
    double amount = 0;
    FeeModel fee = FeeModel();


    if ( state.fees.length == 1 ) {
      fee = state.fees[0];
    }
    else {
      for ( FeeModel item in state.fees ) {
        if ( state.amount >= item.minAmount && state.amount <= item.maxAmount ) {
          fee = item;
          break;
        }
      }
    }



    if ( fee.amountType == 'FIXED' ) {
      amount = fee.amount;
    }
    else {
      amount = (fee.amount / 100) * state.amount;
    }

    state = state.copyWith(
      fee: amount
    );
  }
}
