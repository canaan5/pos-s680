import 'package:json_annotation/json_annotation.dart';

part 'add_beneficiary_request.g.dart';

@JsonSerializable()
class AddBeneficiaryRequest {
  final String serviceType;
  final String recipient;
  final String provider;
  final String? nickname;

  AddBeneficiaryRequest({
    required this.serviceType,
    required this.recipient,
    required this.provider,
    this.nickname,
  });

  factory AddBeneficiaryRequest.fromJson(Map<String, dynamic> json) =>
      _$AddBeneficiaryRequestFromJson(json);

  Map<String, dynamic> toJson() => _$AddBeneficiaryRequestToJson(this);
}
