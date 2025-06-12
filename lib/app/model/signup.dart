import 'package:freezed_annotation/freezed_annotation.dart';

part 'signup.freezed.dart';

@freezed
class SignupModel with _$SignupModel {
  factory SignupModel({
    @Default('') String accountNumber,
    @Default('') String firstName,
    @Default('') String lastName,
    @Default('') String middleName,
    @Default('') String phone,
    @Default('') String serial,
    @Default('') String email,
    @Default('') String address,
    @Default('') String state,
    @Default('') String country,
    @Default('') String bvn,
    @Default('MALE') String gender,
    @Default('') String dob,
    @Default('') String password,
    @Default('') String pin,
    @Default('') String referralCode,
  }) = _SignupModel;
}
