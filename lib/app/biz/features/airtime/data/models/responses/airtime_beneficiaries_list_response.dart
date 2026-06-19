import 'package:json_annotation/json_annotation.dart';
import 'airtime_beneficiary_response.dart';

part 'airtime_beneficiaries_list_response.g.dart';

/// API response structure for beneficiaries list
@JsonSerializable()
class AirtimeBeneficiariesListResponse {
  final List<AirtimeBeneficiaryResponse> beneficiaries;

  AirtimeBeneficiariesListResponse({required this.beneficiaries});

  factory AirtimeBeneficiariesListResponse.fromJson(
    Map<String, dynamic> json,
  ) => _$AirtimeBeneficiariesListResponseFromJson(json);

  Map<String, dynamic> toJson() =>
      _$AirtimeBeneficiariesListResponseToJson(this);
}
