import 'package:json_annotation/json_annotation.dart';

part 'data_beneficiary_response.g.dart';

@JsonSerializable()
class DataBeneficiaryResponse {
  final String id;
  final String userId;
  final String serviceType;
  final String recipient;
  final String provider;
  final String? nickname;
  final Map<String, dynamic>? metadata;
  final String createdAt;
  final String updatedAt;

  DataBeneficiaryResponse({
    required this.id,
    required this.userId,
    required this.serviceType,
    required this.recipient,
    required this.provider,
    this.nickname,
    this.metadata,
    required this.createdAt,
    required this.updatedAt,
  });

  factory DataBeneficiaryResponse.fromJson(Map<String, dynamic> json) =>
      _$DataBeneficiaryResponseFromJson(json);

  Map<String, dynamic> toJson() => _$DataBeneficiaryResponseToJson(this);
}
