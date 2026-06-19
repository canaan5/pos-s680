import 'package:json_annotation/json_annotation.dart';

part 'validate_meter_response.g.dart';

@JsonSerializable()
class ValidateMeterResponse {
  @JsonKey(name: 'accountName')
  final String customerName;

  @JsonKey(name: 'meterNumber')
  final String meterNumber;

  @JsonKey(name: 'minimumAmountPayable')
  final double? minimumAmountPayable;

  ValidateMeterResponse({
    required this.customerName,
    required this.meterNumber,
    this.minimumAmountPayable,
  });

  factory ValidateMeterResponse.fromJson(Map<String, dynamic> json) =>
      _$ValidateMeterResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ValidateMeterResponseToJson(this);
}
