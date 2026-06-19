import 'package:json_annotation/json_annotation.dart';

part 'validate_betting_request.g.dart';

@JsonSerializable()
class ValidateBettingRequest {
  @JsonKey(name: 'customerId')
  final String customerId;

  @JsonKey(name: 'provider')
  final String provider;

  ValidateBettingRequest({required this.customerId, required this.provider});

  factory ValidateBettingRequest.fromJson(Map<String, dynamic> json) =>
      _$ValidateBettingRequestFromJson(json);

  Map<String, dynamic> toJson() => _$ValidateBettingRequestToJson(this);
}
