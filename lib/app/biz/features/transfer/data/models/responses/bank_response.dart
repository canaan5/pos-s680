import 'package:json_annotation/json_annotation.dart';

part 'bank_response.g.dart';

@JsonSerializable()
class BankResponse {
  final String code;
  final String name;

  @JsonKey(name: 'logo_url')
  final String? logoUrl;

  @JsonKey(name: 'is_active')
  final bool isActive;

  @JsonKey(name: 'supports_nip', defaultValue: true)
  final bool supportsNip;

  const BankResponse({
    required this.code,
    required this.name,
    this.logoUrl,
    required this.isActive,
    this.supportsNip = true,
  });

  factory BankResponse.fromJson(Map<String, dynamic> json) =>
      _$BankResponseFromJson(json);

  Map<String, dynamic> toJson() => _$BankResponseToJson(this);
}
