import 'package:json_annotation/json_annotation.dart';

part 'validate_meter_request.g.dart';

@JsonSerializable()
class ValidateMeterRequest {
  @JsonKey(name: 'meter')
  final String meterNumber;

  @JsonKey(name: 'disco')
  final String provider;

  @JsonKey(name: 'vendType')
  final String meterType;

  ValidateMeterRequest({
    required this.meterNumber,
    required this.provider,
    required this.meterType,
  });

  factory ValidateMeterRequest.fromJson(Map<String, dynamic> json) =>
      _$ValidateMeterRequestFromJson(json);

  Map<String, dynamic> toJson() => _$ValidateMeterRequestToJson(this);
}
