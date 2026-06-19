import 'package:json_annotation/json_annotation.dart';
import 'data_beneficiary_response.dart';

part 'data_beneficiaries_list_response.g.dart';

@JsonSerializable()
class DataBeneficiariesListResponse {
  final List<DataBeneficiaryResponse> beneficiaries;
  final int? total;
  final int? page;
  final int? limit;

  DataBeneficiariesListResponse({
    required this.beneficiaries,
    this.total,
    this.page,
    this.limit,
  });

  factory DataBeneficiariesListResponse.fromJson(Map<String, dynamic> json) =>
      _$DataBeneficiariesListResponseFromJson(json);

  Map<String, dynamic> toJson() => _$DataBeneficiariesListResponseToJson(this);
}
