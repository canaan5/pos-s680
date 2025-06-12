// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'bank_list.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

BankListDto _$BankListDtoFromJson(Map<String, dynamic> json) {
  return _BankListDto.fromJson(json);
}

/// @nodoc
mixin _$BankListDto {
  String get code => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;

  /// Serializes this BankListDto to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of BankListDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $BankListDtoCopyWith<BankListDto> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $BankListDtoCopyWith<$Res> {
  factory $BankListDtoCopyWith(
          BankListDto value, $Res Function(BankListDto) then) =
      _$BankListDtoCopyWithImpl<$Res, BankListDto>;
  @useResult
  $Res call({String code, String name});
}

/// @nodoc
class _$BankListDtoCopyWithImpl<$Res, $Val extends BankListDto>
    implements $BankListDtoCopyWith<$Res> {
  _$BankListDtoCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of BankListDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? code = null,
    Object? name = null,
  }) {
    return _then(_value.copyWith(
      code: null == code
          ? _value.code
          : code // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$BankListDtoImplCopyWith<$Res>
    implements $BankListDtoCopyWith<$Res> {
  factory _$$BankListDtoImplCopyWith(
          _$BankListDtoImpl value, $Res Function(_$BankListDtoImpl) then) =
      __$$BankListDtoImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String code, String name});
}

/// @nodoc
class __$$BankListDtoImplCopyWithImpl<$Res>
    extends _$BankListDtoCopyWithImpl<$Res, _$BankListDtoImpl>
    implements _$$BankListDtoImplCopyWith<$Res> {
  __$$BankListDtoImplCopyWithImpl(
      _$BankListDtoImpl _value, $Res Function(_$BankListDtoImpl) _then)
      : super(_value, _then);

  /// Create a copy of BankListDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? code = null,
    Object? name = null,
  }) {
    return _then(_$BankListDtoImpl(
      code: null == code
          ? _value.code
          : code // ignore: cast_nullable_to_non_nullable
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
class _$BankListDtoImpl implements _BankListDto {
  _$BankListDtoImpl({this.code = '', this.name = ''});

  factory _$BankListDtoImpl.fromJson(Map<String, dynamic> json) =>
      _$$BankListDtoImplFromJson(json);

  @override
  @JsonKey()
  final String code;
  @override
  @JsonKey()
  final String name;

  @override
  String toString() {
    return 'BankListDto(code: $code, name: $name)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$BankListDtoImpl &&
            (identical(other.code, code) || other.code == code) &&
            (identical(other.name, name) || other.name == name));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, code, name);

  /// Create a copy of BankListDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$BankListDtoImplCopyWith<_$BankListDtoImpl> get copyWith =>
      __$$BankListDtoImplCopyWithImpl<_$BankListDtoImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$BankListDtoImplToJson(
      this,
    );
  }
}

abstract class _BankListDto implements BankListDto {
  factory _BankListDto({final String code, final String name}) =
      _$BankListDtoImpl;

  factory _BankListDto.fromJson(Map<String, dynamic> json) =
      _$BankListDtoImpl.fromJson;

  @override
  String get code;
  @override
  String get name;

  /// Create a copy of BankListDto
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$BankListDtoImplCopyWith<_$BankListDtoImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
