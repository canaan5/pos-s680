import 'package:json_annotation/json_annotation.dart';
import 'tv_beneficiary_response.dart';

part 'tv_beneficiaries_list_response.g.dart';

@JsonSerializable()
class TVBeneficiariesListResponse {
  final String status;
  final String message;

  @JsonKey(name: 'data')
  final List<TVBeneficiaryResponse> beneficiaries;

  TVBeneficiariesListResponse({
    required this.status,
    required this.message,
    this.beneficiaries = const [],
  });

  factory TVBeneficiariesListResponse.fromJson(Map<String, dynamic> json) =>
      _$TVBeneficiariesListResponseFromJson(json);

  Map<String, dynamic> toJson() => _$TVBeneficiariesListResponseToJson(this);
}
