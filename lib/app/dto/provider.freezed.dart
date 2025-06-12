// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'provider.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

ProviderDto _$ProviderDtoFromJson(Map<String, dynamic> json) {
  return _ProviderDto.fromJson(json);
}

/// @nodoc
mixin _$ProviderDto {
  String get id => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;

  /// Serializes this ProviderDto to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of ProviderDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ProviderDtoCopyWith<ProviderDto> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ProviderDtoCopyWith<$Res> {
  factory $ProviderDtoCopyWith(
          ProviderDto value, $Res Function(ProviderDto) then) =
      _$ProviderDtoCopyWithImpl<$Res, ProviderDto>;
  @useResult
  $Res call({String id, String name});
}

/// @nodoc
class _$ProviderDtoCopyWithImpl<$Res, $Val extends ProviderDto>
    implements $ProviderDtoCopyWith<$Res> {
  _$ProviderDtoCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ProviderDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$ProviderDtoImplCopyWith<$Res>
    implements $ProviderDtoCopyWith<$Res> {
  factory _$$ProviderDtoImplCopyWith(
          _$ProviderDtoImpl value, $Res Function(_$ProviderDtoImpl) then) =
      __$$ProviderDtoImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String id, String name});
}

/// @nodoc
class __$$ProviderDtoImplCopyWithImpl<$Res>
    extends _$ProviderDtoCopyWithImpl<$Res, _$ProviderDtoImpl>
    implements _$$ProviderDtoImplCopyWith<$Res> {
  __$$ProviderDtoImplCopyWithImpl(
      _$ProviderDtoImpl _value, $Res Function(_$ProviderDtoImpl) _then)
      : super(_value, _then);

  /// Create a copy of ProviderDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
  }) {
    return _then(_$ProviderDtoImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$ProviderDtoImpl implements _ProviderDto {
  _$ProviderDtoImpl({this.id = '', this.name = ''});

  factory _$ProviderDtoImpl.fromJson(Map<String, dynamic> json) =>
      _$$ProviderDtoImplFromJson(json);

  @override
  @JsonKey()
  final String id;
  @override
  @JsonKey()
  final String name;

  @override
  String toString() {
    return 'ProviderDto(id: $id, name: $name)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ProviderDtoImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, id, name);

  /// Create a copy of ProviderDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ProviderDtoImplCopyWith<_$ProviderDtoImpl> get copyWith =>
      __$$ProviderDtoImplCopyWithImpl<_$ProviderDtoImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$ProviderDtoImplToJson(
      this,
    );
  }
}

abstract class _ProviderDto implements ProviderDto {
  factory _ProviderDto({final String id, final String name}) =
      _$ProviderDtoImpl;

  factory _ProviderDto.fromJson(Map<String, dynamic> json) =
      _$ProviderDtoImpl.fromJson;

  @override
  String get id;
  @override
  String get name;

  /// Create a copy of ProviderDto
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ProviderDtoImplCopyWith<_$ProviderDtoImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
