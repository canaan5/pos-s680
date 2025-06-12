import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kashpay_pos/app/model/signup.dart';


final signupProvider = StateNotifierProvider<SignupProvider, SignupModel>((ref) => SignupProvider(SignupModel()));

class SignupProvider extends StateNotifier<SignupModel> {
  SignupProvider(SignupModel? initialLoading) : super(initialLoading ?? SignupModel());

  void onAccountNumber(String value) {
    state = state.copyWith(
      accountNumber: value,
    );
  }

  void onFirstName(String value) {
    state = state.copyWith(
      firstName: value,
    );
  }

  void onMiddleName(String value) {
    state = state.copyWith(
      middleName: value,
    );
  }

  void onLastName(String value) {
    state = state.copyWith(
      lastName: value,
    );
  }

  void onPhone(String value) {
    state = state.copyWith(
      phone: value,
    );
  }

  void onSerial(String value) {
    state = state.copyWith(
      serial: value,
    );
  }

  void onEmail(String value) {
    state = state.copyWith(
      email: value,
    );
  }

  void onAddress(String value) {
    state = state.copyWith(
      address: value,
    );
  }

  void onState(String value) {
    state = state.copyWith(
      state: value,
    );
  }

  void onCountry(String value) {
    state = state.copyWith(
      country: value,
    );
  }


  void onBVNChanged(String value) {
    state = state.copyWith(
      bvn: value,
    );
  }

  void onDobChanged(String value) {
    state = state.copyWith(
      dob: value,
    );
  }

  void onGender(String value) {
    state = state.copyWith(
      gender: value,
    );
  }

  void onPassword(String value) {
    state = state.copyWith(
      password: value,
    );
  }

  void onPin(String value) {
    state = state.copyWith(
      pin: value,
    );
  }

  void onReferralCode(String value) {
    state = state.copyWith(
      referralCode: value,
    );
  }
}
