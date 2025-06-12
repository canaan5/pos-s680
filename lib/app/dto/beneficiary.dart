import 'package:freezed_annotation/freezed_annotation.dart';
part 'beneficiary.freezed.dart';
part 'beneficiary.g.dart';


@freezed
class BeneficiaryDto with _$BeneficiaryDto {
  @JsonSerializable(fieldRename: FieldRename.snake)
  factory BeneficiaryDto({
    @Default('') String service,
    @Default('') String provider,
    @Default('') String name,
    @Default('') String accountNumber,
    @Default('') String accountNo,
    @Default('') String bank,
    @Default('') String code,
    @Default('') String recipient,
    @Default(0) double amount,
    @Default(false) bool selected,
  }) = _BeneficiaryDto;

  static const fromJsonFactory = _$BeneficiaryDtoFromJson;

  factory BeneficiaryDto.fromJson(Map<String, dynamic> json) => _$BeneficiaryDtoFromJson(json);
}