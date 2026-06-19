import 'package:json_annotation/json_annotation.dart';

part 'validate_smart_card_response.g.dart';

@JsonSerializable()
class ValidateSmartCardResponse {
  @JsonKey(name: 'accountName')
  final String customerName;

  @JsonKey(name: 'smartCardNumber')
  final String smartCardNumber;

  @JsonKey(name: 'currentBouquet')
  final CurrentPackage? currentPackage;

  ValidateSmartCardResponse({
    required this.customerName,
    required this.smartCardNumber,
    this.currentPackage,
  });

  factory ValidateSmartCardResponse.fromJson(Map<String, dynamic> json) =>
      _$ValidateSmartCardResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ValidateSmartCardResponseToJson(this);
}

@JsonSerializable()
class CurrentPackage {
  final String code;
  final String name;

  CurrentPackage({required this.code, required this.name});

  factory CurrentPackage.fromJson(Map<String, dynamic> json) =>
      _$CurrentPackageFromJson(json);

  Map<String, dynamic> toJson() => _$CurrentPackageToJson(this);
}
