import 'package:json_annotation/json_annotation.dart';

part 'validate_account_response.g.dart';

@JsonSerializable()
class ValidateAccountResponse {
  @JsonKey(name: 'account_number')
  final String accountNumber;

  @JsonKey(name: 'account_name')
  final String accountName;

  @JsonKey(name: 'bank_code')
  final String bankCode;

  @JsonKey(name: 'bank_name')
  final String bankName;

  @JsonKey(name: 'name_enquiry_ref')
  final String? nameEnquiryRef;

  const ValidateAccountResponse({
    required this.accountNumber,
    required this.accountName,
    required this.bankCode,
    required this.bankName,
    this.nameEnquiryRef,
  });

  factory ValidateAccountResponse.fromJson(Map<String, dynamic> json) =>
      _$ValidateAccountResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ValidateAccountResponseToJson(this);
}
