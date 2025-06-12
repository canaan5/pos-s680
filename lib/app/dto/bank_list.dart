import 'package:freezed_annotation/freezed_annotation.dart';
part 'bank_list.freezed.dart';
part 'bank_list.g.dart';


@freezed
class BankListDto with _$BankListDto {

  factory BankListDto({
    @Default('') String code,
    @Default('') String name,
  }) = _BankListDto;

  static const fromJsonFactory = _$BankListDtoFromJson;

  factory BankListDto.fromJson(Map<String, dynamic> json) => _$BankListDtoFromJson(json);
}