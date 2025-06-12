import 'package:freezed_annotation/freezed_annotation.dart';
part 'service_provider.freezed.dart';
part 'service_provider.g.dart';


@freezed
class ServiceProviderDto with _$ServiceProviderDto {

  factory ServiceProviderDto({
    @Default('') String name,
    @Default('') String service,
    @Default('') String slug,
    @Default('') String logo,
    @Default(0) double minAmount,
    @Default(0) double maxAmount,
  }) = _ServiceProviderDto;

  static const fromJsonFactory = _$ServiceProviderDtoFromJson;

  factory ServiceProviderDto.fromJson(Map<String, dynamic> json) => _$ServiceProviderDtoFromJson(json);
}