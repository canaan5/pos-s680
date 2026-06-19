import 'package:json_annotation/json_annotation.dart';

part 'validate_account_request.g.dart';

@JsonSerializable()
class ValidateAccountRequest {
  @JsonKey(name: 'account_number')
  final String accountNumber;

  @JsonKey(name: 'bank_code')
  final String bankCode;

  const ValidateAccountRequest({
    required this.accountNumber,
    required this.bankCode,
  });

  factory ValidateAccountRequest.fromJson(Map<String, dynamic> json) =>
      _$ValidateAccountRequestFromJson(json);

  Map<String, dynamic> toJson() => _$ValidateAccountRequestToJson(this);
}
