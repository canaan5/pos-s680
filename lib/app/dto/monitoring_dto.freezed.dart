// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'monitoring_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

MonitoringProviderDto _$MonitoringProviderDtoFromJson(
    Map<String, dynamic> json) {
  return _MonitoringProviderDto.fromJson(json);
}

/// @nodoc
mixin _$MonitoringProviderDto {
  String get name => throw _privateConstructorUsedError;
  String get slug => throw _privateConstructorUsedError;
  double get uptime => throw _privateConstructorUsedError;
  String get category => throw _privateConstructorUsedError;
  String get status => throw _privateConstructorUsedError;
  int get responseTime => throw _privateConstructorUsedError;

  /// Serializes this MonitoringProviderDto to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of MonitoringProviderDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $MonitoringProviderDtoCopyWith<MonitoringProviderDto> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $MonitoringProviderDtoCopyWith<$Res> {
  factory $MonitoringProviderDtoCopyWith(MonitoringProviderDto value,
          $Res Function(MonitoringProviderDto) then) =
      _$MonitoringProviderDtoCopyWithImpl<$Res, MonitoringProviderDto>;
  @useResult
  $Res call(
      {String name,
      String slug,
      double uptime,
      String category,
      String status,
      int responseTime});
}

/// @nodoc
class _$MonitoringProviderDtoCopyWithImpl<$Res,
        $Val extends MonitoringProviderDto>
    implements $MonitoringProviderDtoCopyWith<$Res> {
  _$MonitoringProviderDtoCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of MonitoringProviderDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? name = null,
    Object? slug = null,
    Object? uptime = null,
    Object? category = null,
    Object? status = null,
    Object? responseTime = null,
  }) {
    return _then(_value.copyWith(
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      slug: null == slug
          ? _value.slug
          : slug // ignore: cast_nullable_to_non_nullable
              as String,
      uptime: null == uptime
          ? _value.uptime
          : uptime // ignore: cast_nullable_to_non_nullable
              as double,
      category: null == category
          ? _value.category
          : category // ignore: cast_nullable_to_non_nullable
              as String,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as String,
      responseTime: null == responseTime
          ? _value.responseTime
          : responseTime // ignore: cast_nullable_to_non_nullable
              as int,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$MonitoringProviderDtoImplCopyWith<$Res>
    implements $MonitoringProviderDtoCopyWith<$Res> {
  factory _$$MonitoringProviderDtoImplCopyWith(
          _$MonitoringProviderDtoImpl value,
          $Res Function(_$MonitoringProviderDtoImpl) then) =
      __$$MonitoringProviderDtoImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String name,
      String slug,
      double uptime,
      String category,
      String status,
      int responseTime});
}

/// @nodoc
class __$$MonitoringProviderDtoImplCopyWithImpl<$Res>
    extends _$MonitoringProviderDtoCopyWithImpl<$Res,
        _$MonitoringProviderDtoImpl>
    implements _$$MonitoringProviderDtoImplCopyWith<$Res> {
  __$$MonitoringProviderDtoImplCopyWithImpl(_$MonitoringProviderDtoImpl _value,
      $Res Function(_$MonitoringProviderDtoImpl) _then)
      : super(_value, _then);

  /// Create a copy of MonitoringProviderDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? name = null,
    Object? slug = null,
    Object? uptime = null,
    Object? category = null,
    Object? status = null,
    Object? responseTime = null,
  }) {
    return _then(_$MonitoringProviderDtoImpl(
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      slug: null == slug
          ? _value.slug
          : slug // ignore: cast_nullable_to_non_nullable
              as String,
      uptime: null == uptime
          ? _value.uptime
          : uptime // ignore: cast_nullable_to_non_nullable
              as double,
      category: null == category
          ? _value.category
          : category // ignore: cast_nullable_to_non_nullable
              as String,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as String,
      responseTime: null == responseTime
          ? _value.responseTime
          : responseTime // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$MonitoringProviderDtoImpl implements _MonitoringProviderDto {
  _$MonitoringProviderDtoImpl(
      {this.name = '',
      this.slug = '',
      this.uptime = 0.0,
      this.category = '',
      this.status = 'up',
      this.responseTime = 0});

  factory _$MonitoringProviderDtoImpl.fromJson(Map<String, dynamic> json) =>
      _$$MonitoringProviderDtoImplFromJson(json);

  @override
  @JsonKey()
  final String name;
  @override
  @JsonKey()
  final String slug;
  @override
  @JsonKey()
  final double uptime;
  @override
  @JsonKey()
  final String category;
  @override
  @JsonKey()
  final String status;
  @override
  @JsonKey()
  final int responseTime;

  @override
  String toString() {
    return 'MonitoringProviderDto(name: $name, slug: $slug, uptime: $uptime, category: $category, status: $status, responseTime: $responseTime)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$MonitoringProviderDtoImpl &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.slug, slug) || other.slug == slug) &&
            (identical(other.uptime, uptime) || other.uptime == uptime) &&
            (identical(other.category, category) ||
                other.category == category) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.responseTime, responseTime) ||
                other.responseTime == responseTime));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType, name, slug, uptime, category, status, responseTime);

  /// Create a copy of MonitoringProviderDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$MonitoringProviderDtoImplCopyWith<_$MonitoringProviderDtoImpl>
      get copyWith => __$$MonitoringProviderDtoImplCopyWithImpl<
          _$MonitoringProviderDtoImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$MonitoringProviderDtoImplToJson(
      this,
    );
  }
}

abstract class _MonitoringProviderDto implements MonitoringProviderDto {
  factory _MonitoringProviderDto(
      {final String name,
      final String slug,
      final double uptime,
      final String category,
      final String status,
      final int responseTime}) = _$MonitoringProviderDtoImpl;

  factory _MonitoringProviderDto.fromJson(Map<String, dynamic> json) =
      _$MonitoringProviderDtoImpl.fromJson;

  @override
  String get name;
  @override
  String get slug;
  @override
  double get uptime;
  @override
  String get category;
  @override
  String get status;
  @override
  int get responseTime;

  /// Create a copy of MonitoringProviderDto
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$MonitoringProviderDtoImplCopyWith<_$MonitoringProviderDtoImpl>
      get copyWith => throw _privateConstructorUsedError;
}

MonitoringCategoryDto _$MonitoringCategoryDtoFromJson(
    Map<String, dynamic> json) {
  return _MonitoringCategoryDto.fromJson(json);
}

/// @nodoc
mixin _$MonitoringCategoryDto {
  String get name => throw _privateConstructorUsedError;
  String get slug => throw _privateConstructorUsedError;
  List<MonitoringProviderDto> get providers =>
      throw _privateConstructorUsedError;

  /// Serializes this MonitoringCategoryDto to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of MonitoringCategoryDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $MonitoringCategoryDtoCopyWith<MonitoringCategoryDto> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $MonitoringCategoryDtoCopyWith<$Res> {
  factory $MonitoringCategoryDtoCopyWith(MonitoringCategoryDto value,
          $Res Function(MonitoringCategoryDto) then) =
      _$MonitoringCategoryDtoCopyWithImpl<$Res, MonitoringCategoryDto>;
  @useResult
  $Res call({String name, String slug, List<MonitoringProviderDto> providers});
}

/// @nodoc
class _$MonitoringCategoryDtoCopyWithImpl<$Res,
        $Val extends MonitoringCategoryDto>
    implements $MonitoringCategoryDtoCopyWith<$Res> {
  _$MonitoringCategoryDtoCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of MonitoringCategoryDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? name = null,
    Object? slug = null,
    Object? providers = null,
  }) {
    return _then(_value.copyWith(
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      slug: null == slug
          ? _value.slug
          : slug // ignore: cast_nullable_to_non_nullable
              as String,
      providers: null == providers
          ? _value.providers
          : providers // ignore: cast_nullable_to_non_nullable
              as List<MonitoringProviderDto>,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$MonitoringCategoryDtoImplCopyWith<$Res>
    implements $MonitoringCategoryDtoCopyWith<$Res> {
  factory _$$MonitoringCategoryDtoImplCopyWith(
          _$MonitoringCategoryDtoImpl value,
          $Res Function(_$MonitoringCategoryDtoImpl) then) =
      __$$MonitoringCategoryDtoImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String name, String slug, List<MonitoringProviderDto> providers});
}

/// @nodoc
class __$$MonitoringCategoryDtoImplCopyWithImpl<$Res>
    extends _$MonitoringCategoryDtoCopyWithImpl<$Res,
        _$MonitoringCategoryDtoImpl>
    implements _$$MonitoringCategoryDtoImplCopyWith<$Res> {
  __$$MonitoringCategoryDtoImplCopyWithImpl(_$MonitoringCategoryDtoImpl _value,
      $Res Function(_$MonitoringCategoryDtoImpl) _then)
      : super(_value, _then);

  /// Create a copy of MonitoringCategoryDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? name = null,
    Object? slug = null,
    Object? providers = null,
  }) {
    return _then(_$MonitoringCategoryDtoImpl(
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      slug: null == slug
          ? _value.slug
          : slug // ignore: cast_nullable_to_non_nullable
              as String,
      providers: null == providers
          ? _value._providers
          : providers // ignore: cast_nullable_to_non_nullable
              as List<MonitoringProviderDto>,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$MonitoringCategoryDtoImpl implements _MonitoringCategoryDto {
  _$MonitoringCategoryDtoImpl(
      {this.name = '',
      this.slug = '',
      final List<MonitoringProviderDto> providers = const []})
      : _providers = providers;

  factory _$MonitoringCategoryDtoImpl.fromJson(Map<String, dynamic> json) =>
      _$$MonitoringCategoryDtoImplFromJson(json);

  @override
  @JsonKey()
  final String name;
  @override
  @JsonKey()
  final String slug;
  final List<MonitoringProviderDto> _providers;
  @override
  @JsonKey()
  List<MonitoringProviderDto> get providers {
    if (_providers is EqualUnmodifiableListView) return _providers;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_providers);
  }

  @override
  String toString() {
    return 'MonitoringCategoryDto(name: $name, slug: $slug, providers: $providers)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$MonitoringCategoryDtoImpl &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.slug, slug) || other.slug == slug) &&
            const DeepCollectionEquality()
                .equals(other._providers, _providers));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType, name, slug, const DeepCollectionEquality().hash(_providers));

  /// Create a copy of MonitoringCategoryDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$MonitoringCategoryDtoImplCopyWith<_$MonitoringCategoryDtoImpl>
      get copyWith => __$$MonitoringCategoryDtoImplCopyWithImpl<
          _$MonitoringCategoryDtoImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$MonitoringCategoryDtoImplToJson(
      this,
    );
  }
}

abstract class _MonitoringCategoryDto implements MonitoringCategoryDto {
  factory _MonitoringCategoryDto(
          {final String name,
          final String slug,
          final List<MonitoringProviderDto> providers}) =
      _$MonitoringCategoryDtoImpl;

  factory _MonitoringCategoryDto.fromJson(Map<String, dynamic> json) =
      _$MonitoringCategoryDtoImpl.fromJson;

  @override
  String get name;
  @override
  String get slug;
  @override
  List<MonitoringProviderDto> get providers;

  /// Create a copy of MonitoringCategoryDto
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$MonitoringCategoryDtoImplCopyWith<_$MonitoringCategoryDtoImpl>
      get copyWith => throw _privateConstructorUsedError;
}

MonitoringResponseDto _$MonitoringResponseDtoFromJson(
    Map<String, dynamic> json) {
  return _MonitoringResponseDto.fromJson(json);
}

/// @nodoc
mixin _$MonitoringResponseDto {
  bool get success => throw _privateConstructorUsedError;
  String get message => throw _privateConstructorUsedError;
  List<MonitoringCategoryDto> get data => throw _privateConstructorUsedError;

  /// Serializes this MonitoringResponseDto to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of MonitoringResponseDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $MonitoringResponseDtoCopyWith<MonitoringResponseDto> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $MonitoringResponseDtoCopyWith<$Res> {
  factory $MonitoringResponseDtoCopyWith(MonitoringResponseDto value,
          $Res Function(MonitoringResponseDto) then) =
      _$MonitoringResponseDtoCopyWithImpl<$Res, MonitoringResponseDto>;
  @useResult
  $Res call({bool success, String message, List<MonitoringCategoryDto> data});
}

/// @nodoc
class _$MonitoringResponseDtoCopyWithImpl<$Res,
        $Val extends MonitoringResponseDto>
    implements $MonitoringResponseDtoCopyWith<$Res> {
  _$MonitoringResponseDtoCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of MonitoringResponseDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? success = null,
    Object? message = null,
    Object? data = null,
  }) {
    return _then(_value.copyWith(
      success: null == success
          ? _value.success
          : success // ignore: cast_nullable_to_non_nullable
              as bool,
      message: null == message
          ? _value.message
          : message // ignore: cast_nullable_to_non_nullable
              as String,
      data: null == data
          ? _value.data
          : data // ignore: cast_nullable_to_non_nullable
              as List<MonitoringCategoryDto>,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$MonitoringResponseDtoImplCopyWith<$Res>
    implements $MonitoringResponseDtoCopyWith<$Res> {
  factory _$$MonitoringResponseDtoImplCopyWith(
          _$MonitoringResponseDtoImpl value,
          $Res Function(_$MonitoringResponseDtoImpl) then) =
      __$$MonitoringResponseDtoImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({bool success, String message, List<MonitoringCategoryDto> data});
}

/// @nodoc
class __$$MonitoringResponseDtoImplCopyWithImpl<$Res>
    extends _$MonitoringResponseDtoCopyWithImpl<$Res,
        _$MonitoringResponseDtoImpl>
    implements _$$MonitoringResponseDtoImplCopyWith<$Res> {
  __$$MonitoringResponseDtoImplCopyWithImpl(_$MonitoringResponseDtoImpl _value,
      $Res Function(_$MonitoringResponseDtoImpl) _then)
      : super(_value, _then);

  /// Create a copy of MonitoringResponseDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? success = null,
    Object? message = null,
    Object? data = null,
  }) {
    return _then(_$MonitoringResponseDtoImpl(
      success: null == success
          ? _value.success
          : success // ignore: cast_nullable_to_non_nullable
              as bool,
      message: null == message
          ? _value.message
          : message // ignore: cast_nullable_to_non_nullable
              as String,
      data: null == data
          ? _value._data
          : data // ignore: cast_nullable_to_non_nullable
              as List<MonitoringCategoryDto>,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$MonitoringResponseDtoImpl implements _MonitoringResponseDto {
  _$MonitoringResponseDtoImpl(
      {this.success = true,
      this.message = '',
      final List<MonitoringCategoryDto> data = const []})
      : _data = data;

  factory _$MonitoringResponseDtoImpl.fromJson(Map<String, dynamic> json) =>
      _$$MonitoringResponseDtoImplFromJson(json);

  @override
  @JsonKey()
  final bool success;
  @override
  @JsonKey()
  final String message;
  final List<MonitoringCategoryDto> _data;
  @override
  @JsonKey()
  List<MonitoringCategoryDto> get data {
    if (_data is EqualUnmodifiableListView) return _data;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_data);
  }

  @override
  String toString() {
    return 'MonitoringResponseDto(success: $success, message: $message, data: $data)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$MonitoringResponseDtoImpl &&
            (identical(other.success, success) || other.success == success) &&
            (identical(other.message, message) || other.message == message) &&
            const DeepCollectionEquality().equals(other._data, _data));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, success, message,
      const DeepCollectionEquality().hash(_data));

  /// Create a copy of MonitoringResponseDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$MonitoringResponseDtoImplCopyWith<_$MonitoringResponseDtoImpl>
      get copyWith => __$$MonitoringResponseDtoImplCopyWithImpl<
          _$MonitoringResponseDtoImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$MonitoringResponseDtoImplToJson(
      this,
    );
  }
}

abstract class _MonitoringResponseDto implements MonitoringResponseDto {
  factory _MonitoringResponseDto(
      {final bool success,
      final String message,
      final List<MonitoringCategoryDto> data}) = _$MonitoringResponseDtoImpl;

  factory _MonitoringResponseDto.fromJson(Map<String, dynamic> json) =
      _$MonitoringResponseDtoImpl.fromJson;

  @override
  bool get success;
  @override
  String get message;
  @override
  List<MonitoringCategoryDto> get data;

  /// Create a copy of MonitoringResponseDto
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$MonitoringResponseDtoImplCopyWith<_$MonitoringResponseDtoImpl>
      get copyWith => throw _privateConstructorUsedError;
}
