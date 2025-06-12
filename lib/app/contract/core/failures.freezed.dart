// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'failures.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$ServerFailure<T> {
  Object? get message => throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(T? message) serverError,
    required TResult Function(bool? success, String? message,
            Map<dynamic, dynamic>? data, Map<dynamic, dynamic>? errors)
        apiFailure,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(T? message)? serverError,
    TResult? Function(bool? success, String? message,
            Map<dynamic, dynamic>? data, Map<dynamic, dynamic>? errors)?
        apiFailure,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(T? message)? serverError,
    TResult Function(bool? success, String? message,
            Map<dynamic, dynamic>? data, Map<dynamic, dynamic>? errors)?
        apiFailure,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(ServerError<T> value) serverError,
    required TResult Function(ApiFailure<T> value) apiFailure,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(ServerError<T> value)? serverError,
    TResult? Function(ApiFailure<T> value)? apiFailure,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(ServerError<T> value)? serverError,
    TResult Function(ApiFailure<T> value)? apiFailure,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ServerFailureCopyWith<T, $Res> {
  factory $ServerFailureCopyWith(
          ServerFailure<T> value, $Res Function(ServerFailure<T>) then) =
      _$ServerFailureCopyWithImpl<T, $Res, ServerFailure<T>>;
}

/// @nodoc
class _$ServerFailureCopyWithImpl<T, $Res, $Val extends ServerFailure<T>>
    implements $ServerFailureCopyWith<T, $Res> {
  _$ServerFailureCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ServerFailure
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc
abstract class _$$ServerErrorImplCopyWith<T, $Res> {
  factory _$$ServerErrorImplCopyWith(_$ServerErrorImpl<T> value,
          $Res Function(_$ServerErrorImpl<T>) then) =
      __$$ServerErrorImplCopyWithImpl<T, $Res>;
  @useResult
  $Res call({T? message});
}

/// @nodoc
class __$$ServerErrorImplCopyWithImpl<T, $Res>
    extends _$ServerFailureCopyWithImpl<T, $Res, _$ServerErrorImpl<T>>
    implements _$$ServerErrorImplCopyWith<T, $Res> {
  __$$ServerErrorImplCopyWithImpl(
      _$ServerErrorImpl<T> _value, $Res Function(_$ServerErrorImpl<T>) _then)
      : super(_value, _then);

  /// Create a copy of ServerFailure
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? message = freezed,
  }) {
    return _then(_$ServerErrorImpl<T>(
      message: freezed == message
          ? _value.message
          : message // ignore: cast_nullable_to_non_nullable
              as T?,
    ));
  }
}

/// @nodoc

class _$ServerErrorImpl<T> implements ServerError<T> {
  const _$ServerErrorImpl({this.message});

  @override
  final T? message;

  @override
  String toString() {
    return 'ServerFailure<$T>.serverError(message: $message)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ServerErrorImpl<T> &&
            const DeepCollectionEquality().equals(other.message, message));
  }

  @override
  int get hashCode =>
      Object.hash(runtimeType, const DeepCollectionEquality().hash(message));

  /// Create a copy of ServerFailure
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ServerErrorImplCopyWith<T, _$ServerErrorImpl<T>> get copyWith =>
      __$$ServerErrorImplCopyWithImpl<T, _$ServerErrorImpl<T>>(
          this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(T? message) serverError,
    required TResult Function(bool? success, String? message,
            Map<dynamic, dynamic>? data, Map<dynamic, dynamic>? errors)
        apiFailure,
  }) {
    return serverError(message);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(T? message)? serverError,
    TResult? Function(bool? success, String? message,
            Map<dynamic, dynamic>? data, Map<dynamic, dynamic>? errors)?
        apiFailure,
  }) {
    return serverError?.call(message);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(T? message)? serverError,
    TResult Function(bool? success, String? message,
            Map<dynamic, dynamic>? data, Map<dynamic, dynamic>? errors)?
        apiFailure,
    required TResult orElse(),
  }) {
    if (serverError != null) {
      return serverError(message);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(ServerError<T> value) serverError,
    required TResult Function(ApiFailure<T> value) apiFailure,
  }) {
    return serverError(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(ServerError<T> value)? serverError,
    TResult? Function(ApiFailure<T> value)? apiFailure,
  }) {
    return serverError?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(ServerError<T> value)? serverError,
    TResult Function(ApiFailure<T> value)? apiFailure,
    required TResult orElse(),
  }) {
    if (serverError != null) {
      return serverError(this);
    }
    return orElse();
  }
}

abstract class ServerError<T> implements ServerFailure<T> {
  const factory ServerError({final T? message}) = _$ServerErrorImpl<T>;

  @override
  T? get message;

  /// Create a copy of ServerFailure
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ServerErrorImplCopyWith<T, _$ServerErrorImpl<T>> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$ApiFailureImplCopyWith<T, $Res> {
  factory _$$ApiFailureImplCopyWith(
          _$ApiFailureImpl<T> value, $Res Function(_$ApiFailureImpl<T>) then) =
      __$$ApiFailureImplCopyWithImpl<T, $Res>;
  @useResult
  $Res call(
      {bool? success,
      String? message,
      Map<dynamic, dynamic>? data,
      Map<dynamic, dynamic>? errors});
}

/// @nodoc
class __$$ApiFailureImplCopyWithImpl<T, $Res>
    extends _$ServerFailureCopyWithImpl<T, $Res, _$ApiFailureImpl<T>>
    implements _$$ApiFailureImplCopyWith<T, $Res> {
  __$$ApiFailureImplCopyWithImpl(
      _$ApiFailureImpl<T> _value, $Res Function(_$ApiFailureImpl<T>) _then)
      : super(_value, _then);

  /// Create a copy of ServerFailure
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? success = freezed,
    Object? message = freezed,
    Object? data = freezed,
    Object? errors = freezed,
  }) {
    return _then(_$ApiFailureImpl<T>(
      success: freezed == success
          ? _value.success
          : success // ignore: cast_nullable_to_non_nullable
              as bool?,
      message: freezed == message
          ? _value.message
          : message // ignore: cast_nullable_to_non_nullable
              as String?,
      data: freezed == data
          ? _value._data
          : data // ignore: cast_nullable_to_non_nullable
              as Map<dynamic, dynamic>?,
      errors: freezed == errors
          ? _value._errors
          : errors // ignore: cast_nullable_to_non_nullable
              as Map<dynamic, dynamic>?,
    ));
  }
}

/// @nodoc

class _$ApiFailureImpl<T> implements ApiFailure<T> {
  const _$ApiFailureImpl(
      {this.success,
      this.message,
      final Map<dynamic, dynamic>? data,
      final Map<dynamic, dynamic>? errors})
      : _data = data,
        _errors = errors;

  @override
  final bool? success;
  @override
  final String? message;
  final Map<dynamic, dynamic>? _data;
  @override
  Map<dynamic, dynamic>? get data {
    final value = _data;
    if (value == null) return null;
    if (_data is EqualUnmodifiableMapView) return _data;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(value);
  }

  final Map<dynamic, dynamic>? _errors;
  @override
  Map<dynamic, dynamic>? get errors {
    final value = _errors;
    if (value == null) return null;
    if (_errors is EqualUnmodifiableMapView) return _errors;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(value);
  }

  @override
  String toString() {
    return 'ServerFailure<$T>.apiFailure(success: $success, message: $message, data: $data, errors: $errors)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ApiFailureImpl<T> &&
            (identical(other.success, success) || other.success == success) &&
            (identical(other.message, message) || other.message == message) &&
            const DeepCollectionEquality().equals(other._data, _data) &&
            const DeepCollectionEquality().equals(other._errors, _errors));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      success,
      message,
      const DeepCollectionEquality().hash(_data),
      const DeepCollectionEquality().hash(_errors));

  /// Create a copy of ServerFailure
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ApiFailureImplCopyWith<T, _$ApiFailureImpl<T>> get copyWith =>
      __$$ApiFailureImplCopyWithImpl<T, _$ApiFailureImpl<T>>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(T? message) serverError,
    required TResult Function(bool? success, String? message,
            Map<dynamic, dynamic>? data, Map<dynamic, dynamic>? errors)
        apiFailure,
  }) {
    return apiFailure(success, message, data, errors);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(T? message)? serverError,
    TResult? Function(bool? success, String? message,
            Map<dynamic, dynamic>? data, Map<dynamic, dynamic>? errors)?
        apiFailure,
  }) {
    return apiFailure?.call(success, message, data, errors);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(T? message)? serverError,
    TResult Function(bool? success, String? message,
            Map<dynamic, dynamic>? data, Map<dynamic, dynamic>? errors)?
        apiFailure,
    required TResult orElse(),
  }) {
    if (apiFailure != null) {
      return apiFailure(success, message, data, errors);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(ServerError<T> value) serverError,
    required TResult Function(ApiFailure<T> value) apiFailure,
  }) {
    return apiFailure(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(ServerError<T> value)? serverError,
    TResult? Function(ApiFailure<T> value)? apiFailure,
  }) {
    return apiFailure?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(ServerError<T> value)? serverError,
    TResult Function(ApiFailure<T> value)? apiFailure,
    required TResult orElse(),
  }) {
    if (apiFailure != null) {
      return apiFailure(this);
    }
    return orElse();
  }
}

abstract class ApiFailure<T> implements ServerFailure<T> {
  const factory ApiFailure(
      {final bool? success,
      final String? message,
      final Map<dynamic, dynamic>? data,
      final Map<dynamic, dynamic>? errors}) = _$ApiFailureImpl<T>;

  bool? get success;
  @override
  String? get message;
  Map<dynamic, dynamic>? get data;
  Map<dynamic, dynamic>? get errors;

  /// Create a copy of ServerFailure
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ApiFailureImplCopyWith<T, _$ApiFailureImpl<T>> get copyWith =>
      throw _privateConstructorUsedError;
}
