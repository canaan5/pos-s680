import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:kashpay_pos/app/model/fee.dart';

part 'payment.freezed.dart';
part 'payment.g.dart';

@freezed
class PaymentModel with _$PaymentModel {

  factory PaymentModel({
    @Default('') String service,
    @Default('') String serviceId,
    @Default('') String provider,
    @Default('') String providerLogo,
    @Default('') String recipient,
    @Default('PREPAID') String type,
    @Default(0) double amount,
    @Default([]) List<FeeModel> fees,
    @Default(0) num fee,
    @Default('') String code,
    @Default('') String phone,
    @Default('') String name,
    @Default('') String accountNumber,
    @Default('') String accountName,
    @Default('') String bank,
    @Default('') String bankCode,
    @Default('') String address,
    @Default('') String narration,
    @Default('') String latitude,
    @Default('') String longitude,
    @Default(null) dynamic paymentData,
    @Default(false) bool saveBeneficiary,
    @Default({}) Map<String, dynamic> package,
  }) = _PaymentModel;

  static const fromJsonFactory = _$PaymentModelFromJson;

  factory PaymentModel.fromJson(Map<String, dynamic> json) =>
      _$PaymentModelFromJson(json);
}
