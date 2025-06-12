// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'power.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

PowerDto _$PowerDtoFromJson(Map<String, dynamic> json) {
  return _PowerDto.fromJson(json);
}

/// @nodoc
mixin _$PowerDto {
  String get name => throw _privateConstructorUsedError;
  String get code => throw _privateConstructorUsedError;

  /// Serializes this PowerDto to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of PowerDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $PowerDtoCopyWith<PowerDto> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $PowerDtoCopyWith<$Res> {
  factory $PowerDtoCopyWith(PowerDto value, $Res Function(PowerDto) then) =
      _$PowerDtoCopyWithImpl<$Res, PowerDto>;
  @useResult
  $Res call({String name, String code});
}

/// @nodoc
class _$PowerDtoCopyWithImpl<$Res, $Val extends PowerDto>
    implements $PowerDtoCopyWith<$Res> {
  _$PowerDtoCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of PowerDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? name = null,
    Object? code = null,
  }) {
    return _then(_value.copyWith(
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      code: null == code
          ? _value.code
          : code // ignore: cast_nullable_to_non_nullable
              as String,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$PowerDtoImplCopyWith<$Res>
    implements $PowerDtoCopyWith<$Res> {
  factory _$$PowerDtoImplCopyWith(
          _$PowerDtoImpl value, $Res Function(_$PowerDtoImpl) then) =
      __$$PowerDtoImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String name, String code});
}

/// @nodoc
class __$$PowerDtoImplCopyWithImpl<$Res>
    extends _$PowerDtoCopyWithImpl<$Res, _$PowerDtoImpl>
    implements _$$PowerDtoImplCopyWith<$Res> {
  __$$PowerDtoImplCopyWithImpl(
      _$PowerDtoImpl _value, $Res Function(_$PowerDtoImpl) _then)
      : super(_value, _then);

  /// Create a copy of PowerDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? name = null,
    Object? code = null,
  }) {
    return _then(_$PowerDtoImpl(
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      code: null == code
          ? _value.code
          : code // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$PowerDtoImpl implements _PowerDto {
  _$PowerDtoImpl({this.name = '', this.code = ''});

  factory _$PowerDtoImpl.fromJson(Map<String, dynamic> json) =>
      _$$PowerDtoImplFromJson(json);

  @override
  @JsonKey()
  final String name;
  @override
  @JsonKey()
  final String code;

  @override
  String toString() {
    return 'PowerDto(name: $name, code: $code)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$PowerDtoImpl &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.code, code) || other.code == code));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, name, code);

  /// Create a copy of PowerDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$PowerDtoImplCopyWith<_$PowerDtoImpl> get copyWith =>
      __$$PowerDtoImplCopyWithImpl<_$PowerDtoImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$PowerDtoImplToJson(
      this,
    );
  }
}

abstract class _PowerDto implements PowerDto {
  factory _PowerDto({final String name, final String code}) = _$PowerDtoImpl;

  factory _PowerDto.fromJson(Map<String, dynamic> json) =
      _$PowerDtoImpl.fromJson;

  @override
  String get name;
  @override
  String get code;

  /// Create a copy of PowerDto
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$PowerDtoImplCopyWith<_$PowerDtoImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
