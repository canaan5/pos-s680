import 'package:freezed_annotation/freezed_annotation.dart';
part 'packages_dto.freezed.dart';
part 'packages_dto.g.dart';


@freezed
class PackagesDto with _$PackagesDto {

  factory PackagesDto({
    @Default('') String name,
    @Default('') String code,
    @Default(0) double amount,
    @Default('') String validity,
  }) = _PackagesDto;

  static const fromJsonFactory = _$PackagesDtoFromJson;

  factory PackagesDto.fromJson(Map<String, dynamic> json) => _$PackagesDtoFromJson(json);
}
