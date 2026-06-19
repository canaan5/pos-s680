import 'package:json_annotation/json_annotation.dart';

part 'validate_smart_card_request.g.dart';

@JsonSerializable()
class ValidateSmartCardRequest {
  @JsonKey(name: 'smartCardNumber')
  final String smartCardNumber;

  @JsonKey(name: 'provider')
  final String provider;

  ValidateSmartCardRequest({
    required this.smartCardNumber,
    required this.provider,
  });

  factory ValidateSmartCardRequest.fromJson(Map<String, dynamic> json) =>
      _$ValidateSmartCardRequestFromJson(json);

  Map<String, dynamic> toJson() => _$ValidateSmartCardRequestToJson(this);
}
