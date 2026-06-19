import 'package:json_annotation/json_annotation.dart';

part 'beneficiary_response.g.dart';

@JsonSerializable()
class BeneficiaryResponse {
  final String id;

  @JsonKey(name: 'account_number')
  final String accountNumber;

  @JsonKey(name: 'account_name')
  final String accountName;

  @JsonKey(name: 'bank_name')
  final String bankName;

  @JsonKey(name: 'bank_code')
  final String bankCode;

  @JsonKey(name: 'last_transfer_date')
  final String lastTransferDate;

  @JsonKey(name: 'total_transfers')
  final int totalTransfers;

  @JsonKey(name: 'avatar_url')
  final String? avatarUrl;

  const BeneficiaryResponse({
    required this.id,
    required this.accountNumber,
    required this.accountName,
    required this.bankName,
    required this.bankCode,
    required this.lastTransferDate,
    required this.totalTransfers,
    this.avatarUrl,
  });

  factory BeneficiaryResponse.fromJson(Map<String, dynamic> json) =>
      _$BeneficiaryResponseFromJson(json);

  Map<String, dynamic> toJson() => _$BeneficiaryResponseToJson(this);
}
