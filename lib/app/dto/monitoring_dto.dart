import 'package:freezed_annotation/freezed_annotation.dart';

part 'monitoring_dto.freezed.dart';
part 'monitoring_dto.g.dart';

@freezed
class MonitoringProviderDto with _$MonitoringProviderDto {
  factory MonitoringProviderDto({
    @Default('') String name,
    @Default('') String slug,
    @Default(0.0) double uptime,
    @Default('') String category,
    @Default('up') String status,
    @Default(0) int responseTime,
  }) = _MonitoringProviderDto;

  static const fromJsonFactory = _$MonitoringProviderDtoFromJson;

  factory MonitoringProviderDto.fromJson(Map<String, dynamic> json) => 
      _$MonitoringProviderDtoFromJson(json);
}

@freezed
class MonitoringCategoryDto with _$MonitoringCategoryDto {
  factory MonitoringCategoryDto({
    @Default('') String name,
    @Default('') String slug,
    @Default([]) List<MonitoringProviderDto> providers,
  }) = _MonitoringCategoryDto;

  static const fromJsonFactory = _$MonitoringCategoryDtoFromJson;

  factory MonitoringCategoryDto.fromJson(Map<String, dynamic> json) => 
      _$MonitoringCategoryDtoFromJson(json);
}

@freezed
class MonitoringResponseDto with _$MonitoringResponseDto {
  factory MonitoringResponseDto({
    @Default(true) bool success,
    @Default('') String message,
    @Default([]) List<MonitoringCategoryDto> data,
  }) = _MonitoringResponseDto;

  static const fromJsonFactory = _$MonitoringResponseDtoFromJson;

  factory MonitoringResponseDto.fromJson(Map<String, dynamic> json) => 
      _$MonitoringResponseDtoFromJson(json);
}
