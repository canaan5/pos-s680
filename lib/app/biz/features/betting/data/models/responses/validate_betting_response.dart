import 'package:json_annotation/json_annotation.dart';

part 'validate_betting_response.g.dart';

@JsonSerializable()
class ValidateBettingResponse {
  @JsonKey(name: 'accountName')
  final String customerName;

  @JsonKey(name: 'customerId')
  final String customerId;

  @JsonKey(name: 'provider')
  final String? provider;

  ValidateBettingResponse({
    required this.customerName,
    required this.customerId,
    this.provider,
  });

  factory ValidateBettingResponse.fromJson(Map<String, dynamic> json) =>
      _$ValidateBettingResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ValidateBettingResponseToJson(this);
}
