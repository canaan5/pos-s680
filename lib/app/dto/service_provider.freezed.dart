// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'service_provider.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

ServiceProviderDto _$ServiceProviderDtoFromJson(Map<String, dynamic> json) {
  return _ServiceProviderDto.fromJson(json);
}

/// @nodoc
mixin _$ServiceProviderDto {
  String get name => throw _privateConstructorUsedError;
  String get service => throw _privateConstructorUsedError;
  String get slug => throw _privateConstructorUsedError;
  String get logo => throw _privateConstructorUsedError;
  double get minAmount => throw _privateConstructorUsedError;
  double get maxAmount => throw _privateConstructorUsedError;

  /// Serializes this ServiceProviderDto to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of ServiceProviderDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ServiceProviderDtoCopyWith<ServiceProviderDto> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ServiceProviderDtoCopyWith<$Res> {
  factory $ServiceProviderDtoCopyWith(
          ServiceProviderDto value, $Res Function(ServiceProviderDto) then) =
      _$ServiceProviderDtoCopyWithImpl<$Res, ServiceProviderDto>;
  @useResult
  $Res call(
      {String name,
      String service,
      String slug,
      String logo,
      double minAmount,
      double maxAmount});
}

/// @nodoc
class _$ServiceProviderDtoCopyWithImpl<$Res, $Val extends ServiceProviderDto>
    implements $ServiceProviderDtoCopyWith<$Res> {
  _$ServiceProviderDtoCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ServiceProviderDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? name = null,
    Object? service = null,
    Object? slug = null,
    Object? logo = null,
    Object? minAmount = null,
    Object? maxAmount = null,
  }) {
    return _then(_value.copyWith(
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      service: null == service
          ? _value.service
          : service // ignore: cast_nullable_to_non_nullable
              as String,
      slug: null == slug
          ? _value.slug
          : slug // ignore: cast_nullable_to_non_nullable
              as String,
      logo: null == logo
          ? _value.logo
          : logo // ignore: cast_nullable_to_non_nullable
              as String,
      minAmount: null == minAmount
          ? _value.minAmount
          : minAmount // ignore: cast_nullable_to_non_nullable
              as double,
      maxAmount: null == maxAmount
          ? _value.maxAmount
          : maxAmount // ignore: cast_nullable_to_non_nullable
              as double,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$ServiceProviderDtoImplCopyWith<$Res>
    implements $ServiceProviderDtoCopyWith<$Res> {
  factory _$$ServiceProviderDtoImplCopyWith(_$ServiceProviderDtoImpl value,
          $Res Function(_$ServiceProviderDtoImpl) then) =
      __$$ServiceProviderDtoImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String name,
      String service,
      String slug,
      String logo,
      double minAmount,
      double maxAmount});
}

/// @nodoc
class __$$ServiceProviderDtoImplCopyWithImpl<$Res>
    extends _$ServiceProviderDtoCopyWithImpl<$Res, _$ServiceProviderDtoImpl>
    implements _$$ServiceProviderDtoImplCopyWith<$Res> {
  __$$ServiceProviderDtoImplCopyWithImpl(_$ServiceProviderDtoImpl _value,
      $Res Function(_$ServiceProviderDtoImpl) _then)
      : super(_value, _then);

  /// Create a copy of ServiceProviderDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? name = null,
    Object? service = null,
    Object? slug = null,
    Object? logo = null,
    Object? minAmount = null,
    Object? maxAmount = null,
  }) {
    return _then(_$ServiceProviderDtoImpl(
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      service: null == service
          ? _value.service
          : service // ignore: cast_nullable_to_non_nullable
              as String,
      slug: null == slug
          ? _value.slug
          : slug // ignore: cast_nullable_to_non_nullable
              as String,
      logo: null == logo
          ? _value.logo
          : logo // ignore: cast_nullable_to_non_nullable
              as String,
      minAmount: null == minAmount
          ? _value.minAmount
          : minAmount // ignore: cast_nullable_to_non_nullable
              as double,
      maxAmount: null == maxAmount
          ? _value.maxAmount
          : maxAmount // ignore: cast_nullable_to_non_nullable
              as double,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$ServiceProviderDtoImpl implements _ServiceProviderDto {
  _$ServiceProviderDtoImpl(
      {this.name = '',
      this.service = '',
      this.slug = '',
      this.logo = '',
      this.minAmount = 0,
      this.maxAmount = 0});

  factory _$ServiceProviderDtoImpl.fromJson(Map<String, dynamic> json) =>
      _$$ServiceProviderDtoImplFromJson(json);

  @override
  @JsonKey()
  final String name;
  @override
  @JsonKey()
  final String service;
  @override
  @JsonKey()
  final String slug;
  @override
  @JsonKey()
  final String logo;
  @override
  @JsonKey()
  final double minAmount;
  @override
  @JsonKey()
  final double maxAmount;

  @override
  String toString() {
    return 'ServiceProviderDto(name: $name, service: $service, slug: $slug, logo: $logo, minAmount: $minAmount, maxAmount: $maxAmount)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ServiceProviderDtoImpl &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.service, service) || other.service == service) &&
            (identical(other.slug, slug) || other.slug == slug) &&
            (identical(other.logo, logo) || other.logo == logo) &&
            (identical(other.minAmount, minAmount) ||
                other.minAmount == minAmount) &&
            (identical(other.maxAmount, maxAmount) ||
                other.maxAmount == maxAmount));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, name, service, slug, logo, minAmount, maxAmount);

  /// Create a copy of ServiceProviderDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ServiceProviderDtoImplCopyWith<_$ServiceProviderDtoImpl> get copyWith =>
      __$$ServiceProviderDtoImplCopyWithImpl<_$ServiceProviderDtoImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$ServiceProviderDtoImplToJson(
      this,
    );
  }
}

abstract class _ServiceProviderDto implements ServiceProviderDto {
  factory _ServiceProviderDto(
      {final String name,
      final String service,
      final String slug,
      final String logo,
      final double minAmount,
      final double maxAmount}) = _$ServiceProviderDtoImpl;

  factory _ServiceProviderDto.fromJson(Map<String, dynamic> json) =
      _$ServiceProviderDtoImpl.fromJson;

  @override
  String get name;
  @override
  String get service;
  @override
  String get slug;
  @override
  String get logo;
  @override
  double get minAmount;
  @override
  double get maxAmount;

  /// Create a copy of ServiceProviderDto
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ServiceProviderDtoImplCopyWith<_$ServiceProviderDtoImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
