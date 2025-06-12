import 'package:freezed_annotation/freezed_annotation.dart';

part 'failures.freezed.dart';

@freezed
class ServerFailure<T> with _$ServerFailure<T> {
  const factory ServerFailure.serverError({T? message}) = ServerError;
  const factory ServerFailure.apiFailure({bool? success, String? message, Map? data, Map? errors}) = ApiFailure;
}
