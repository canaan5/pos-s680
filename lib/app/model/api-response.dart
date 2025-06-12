import 'package:freezed_annotation/freezed_annotation.dart';

part 'api-response.freezed.dart';
part 'api-response.g.dart';

@freezed
class ApiResponse with _$ApiResponse {
  const factory ApiResponse({
    @Default(false) bool success,
    @Default('') String message,
    Map<String, dynamic>? data,
    Map<String, dynamic>? errors,
  }) = _ApiResponse;

  static const fromJsonFactory = _$ApiResponseFromJson;

  factory ApiResponse.fromJson(Map<String, dynamic> json) => _$ApiResponseFromJson(json);
}
