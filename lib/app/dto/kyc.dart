import 'package:freezed_annotation/freezed_annotation.dart';
part 'kyc.freezed.dart';
part 'kyc.g.dart';


@freezed
class KycDto with _$KycDto {

  factory KycDto({
    @Default('') String name,
    @Default('') String tier,
    @Default(0) int dailyLimit,
    @Default(0) int singleCredit,
    @Default(0) int singleDebit,
    @Default(0) int maxBalance,
    @Default('') String requirements,
    @Default('') String benefits,
  }) = _KycDto;

  static const fromJsonFactory = _$KycDtoFromJson;

  factory KycDto.fromJson(Map<String, dynamic> json) => _$KycDtoFromJson(json);
}