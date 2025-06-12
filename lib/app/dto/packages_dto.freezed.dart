// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'packages_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

PackagesDto _$PackagesDtoFromJson(Map<String, dynamic> json) {
  return _PackagesDto.fromJson(json);
}

/// @nodoc
mixin _$PackagesDto {
  String get name => throw _privateConstructorUsedError;
  String get code => throw _privateConstructorUsedError;
  double get amount => throw _privateConstructorUsedError;
  String get validity => throw _privateConstructorUsedError;

  /// Serializes this PackagesDto to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of PackagesDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $PackagesDtoCopyWith<PackagesDto> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $PackagesDtoCopyWith<$Res> {
  factory $PackagesDtoCopyWith(
          PackagesDto value, $Res Function(PackagesDto) then) =
      _$PackagesDtoCopyWithImpl<$Res, PackagesDto>;
  @useResult
  $Res call({String name, String code, double amount, String validity});
}

/// @nodoc
class _$PackagesDtoCopyWithImpl<$Res, $Val extends PackagesDto>
    implements $PackagesDtoCopyWith<$Res> {
  _$PackagesDtoCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of PackagesDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? name = null,
    Object? code = null,
    Object? amount = null,
    Object? validity = null,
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
      amount: null == amount
          ? _value.amount
          : amount // ignore: cast_nullable_to_non_nullable
              as double,
      validity: null == validity
          ? _value.validity
          : validity // ignore: cast_nullable_to_non_nullable
              as String,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$PackagesDtoImplCopyWith<$Res>
    implements $PackagesDtoCopyWith<$Res> {
  factory _$$PackagesDtoImplCopyWith(
          _$PackagesDtoImpl value, $Res Function(_$PackagesDtoImpl) then) =
      __$$PackagesDtoImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String name, String code, double amount, String validity});
}

/// @nodoc
class __$$PackagesDtoImplCopyWithImpl<$Res>
    extends _$PackagesDtoCopyWithImpl<$Res, _$PackagesDtoImpl>
    implements _$$PackagesDtoImplCopyWith<$Res> {
  __$$PackagesDtoImplCopyWithImpl(
      _$PackagesDtoImpl _value, $Res Function(_$PackagesDtoImpl) _then)
      : super(_value, _then);

  /// Create a copy of PackagesDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? name = null,
    Object? code = null,
    Object? amount = null,
    Object? validity = null,
  }) {
    return _then(_$PackagesDtoImpl(
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      code: null == code
          ? _value.code
          : code // ignore: cast_nullable_to_non_nullable
              as String,
      amount: null == amount
          ? _value.amount
          : amount // ignore: cast_nullable_to_non_nullable
              as double,
      validity: null == validity
          ? _value.validity
          : validity // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$PackagesDtoImpl implements _PackagesDto {
  _$PackagesDtoImpl(
      {this.name = '', this.code = '', this.amount = 0, this.validity = ''});

  factory _$PackagesDtoImpl.fromJson(Map<String, dynamic> json) =>
      _$$PackagesDtoImplFromJson(json);

  @override
  @JsonKey()
  final String name;
  @override
  @JsonKey()
  final String code;
  @override
  @JsonKey()
  final double amount;
  @override
  @JsonKey()
  final String validity;

  @override
  String toString() {
    return 'PackagesDto(name: $name, code: $code, amount: $amount, validity: $validity)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$PackagesDtoImpl &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.code, code) || other.code == code) &&
            (identical(other.amount, amount) || other.amount == amount) &&
            (identical(other.validity, validity) ||
                other.validity == validity));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, name, code, amount, validity);

  /// Create a copy of PackagesDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$PackagesDtoImplCopyWith<_$PackagesDtoImpl> get copyWith =>
      __$$PackagesDtoImplCopyWithImpl<_$PackagesDtoImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$PackagesDtoImplToJson(
      this,
    );
  }
}

abstract class _PackagesDto implements PackagesDto {
  factory _PackagesDto(
      {final String name,
      final String code,
      final double amount,
      final String validity}) = _$PackagesDtoImpl;

  factory _PackagesDto.fromJson(Map<String, dynamic> json) =
      _$PackagesDtoImpl.fromJson;

  @override
  String get name;
  @override
  String get code;
  @override
  double get amount;
  @override
  String get validity;

  /// Create a copy of PackagesDto
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$PackagesDtoImplCopyWith<_$PackagesDtoImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
