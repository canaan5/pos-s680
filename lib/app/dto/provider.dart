import 'package:freezed_annotation/freezed_annotation.dart';

part 'provider.freezed.dart';
part 'provider.g.dart';

@freezed
class ProviderDto with _$ProviderDto {

  factory ProviderDto({
    @Default('') String id,
    @Default('') String name,
  }) = _ProviderDto;

  static const fromJsonFactory = _$ProviderDtoFromJson;

  factory ProviderDto.fromJson(Map<String, dynamic> json) =>
      _$ProviderDtoFromJson(json);
}
