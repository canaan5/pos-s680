import 'package:json_annotation/json_annotation.dart';

part 'tv_beneficiary_response.g.dart';

@JsonSerializable()
class TVBeneficiaryResponse {
  final String id;

  @JsonKey(name: 'service_type')
  final String serviceType;

  final String recipient; // The smart card number
  final String provider; // The TV provider (DSTV, GOTV etc)
  final String? nickname;
  final DateTime createdAt;

  TVBeneficiaryResponse({
    required this.id,
    required this.serviceType,
    required this.recipient,
    required this.provider,
    this.nickname,
    required this.createdAt,
  });

  factory TVBeneficiaryResponse.fromJson(Map<String, dynamic> json) =>
      _$TVBeneficiaryResponseFromJson(json);

  Map<String, dynamic> toJson() => _$TVBeneficiaryResponseToJson(this);
}
