import 'package:freezed_annotation/freezed_annotation.dart';

part 'power.freezed.dart';
part 'power.g.dart';


@freezed
class PowerDto with _$PowerDto {

  factory PowerDto({
    @Default('') String name,
    @Default('') String code,
  }) = _PowerDto;

  static const fromJsonFactory = _$PowerDtoFromJson;

  factory PowerDto.fromJson(Map<String, dynamic> json) => _$PowerDtoFromJson(json);
}
