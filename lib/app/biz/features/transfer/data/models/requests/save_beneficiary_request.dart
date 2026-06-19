import 'package:json_annotation/json_annotation.dart';

part 'save_beneficiary_request.g.dart';

@JsonSerializable()
class SaveBeneficiaryRequest {
  @JsonKey(name: 'account_number')
  final String accountNumber;

  @JsonKey(name: 'account_name')
  final String accountName;

  @JsonKey(name: 'bank_name')
  final String bankName;

  @JsonKey(name: 'bank_code')
  final String bankCode;

  final String? nickname;

  const SaveBeneficiaryRequest({
    required this.accountNumber,
    required this.accountName,
    required this.bankName,
    required this.bankCode,
    this.nickname,
  });

  factory SaveBeneficiaryRequest.fromJson(Map<String, dynamic> json) =>
      _$SaveBeneficiaryRequestFromJson(json);

  Map<String, dynamic> toJson() => _$SaveBeneficiaryRequestToJson(this);
}
