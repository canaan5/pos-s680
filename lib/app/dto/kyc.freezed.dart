// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'kyc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

KycDto _$KycDtoFromJson(Map<String, dynamic> json) {
  return _KycDto.fromJson(json);
}

/// @nodoc
mixin _$KycDto {
  String get name => throw _privateConstructorUsedError;
  String get tier => throw _privateConstructorUsedError;
  int get dailyLimit => throw _privateConstructorUsedError;
  int get singleCredit => throw _privateConstructorUsedError;
  int get singleDebit => throw _privateConstructorUsedError;
  int get maxBalance => throw _privateConstructorUsedError;
  String get requirements => throw _privateConstructorUsedError;
  String get benefits => throw _privateConstructorUsedError;

  /// Serializes this KycDto to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of KycDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $KycDtoCopyWith<KycDto> get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $KycDtoCopyWith<$Res> {
  factory $KycDtoCopyWith(KycDto value, $Res Function(KycDto) then) =
      _$KycDtoCopyWithImpl<$Res, KycDto>;
  @useResult
  $Res call(
      {String name,
      String tier,
      int dailyLimit,
      int singleCredit,
      int singleDebit,
      int maxBalance,
      String requirements,
      String benefits});
}

/// @nodoc
class _$KycDtoCopyWithImpl<$Res, $Val extends KycDto>
    implements $KycDtoCopyWith<$Res> {
  _$KycDtoCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of KycDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? name = null,
    Object? tier = null,
    Object? dailyLimit = null,
    Object? singleCredit = null,
    Object? singleDebit = null,
    Object? maxBalance = null,
    Object? requirements = null,
    Object? benefits = null,
  }) {
    return _then(_value.copyWith(
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      tier: null == tier
          ? _value.tier
          : tier // ignore: cast_nullable_to_non_nullable
              as String,
      dailyLimit: null == dailyLimit
          ? _value.dailyLimit
          : dailyLimit // ignore: cast_nullable_to_non_nullable
              as int,
      singleCredit: null == singleCredit
          ? _value.singleCredit
          : singleCredit // ignore: cast_nullable_to_non_nullable
              as int,
      singleDebit: null == singleDebit
          ? _value.singleDebit
          : singleDebit // ignore: cast_nullable_to_non_nullable
              as int,
      maxBalance: null == maxBalance
          ? _value.maxBalance
          : maxBalance // ignore: cast_nullable_to_non_nullable
              as int,
      requirements: null == requirements
          ? _value.requirements
          : requirements // ignore: cast_nullable_to_non_nullable
              as String,
      benefits: null == benefits
          ? _value.benefits
          : benefits // ignore: cast_nullable_to_non_nullable
              as String,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$KycDtoImplCopyWith<$Res> implements $KycDtoCopyWith<$Res> {
  factory _$$KycDtoImplCopyWith(
          _$KycDtoImpl value, $Res Function(_$KycDtoImpl) then) =
      __$$KycDtoImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String name,
      String tier,
      int dailyLimit,
      int singleCredit,
      int singleDebit,
      int maxBalance,
      String requirements,
      String benefits});
}

/// @nodoc
class __$$KycDtoImplCopyWithImpl<$Res>
    extends _$KycDtoCopyWithImpl<$Res, _$KycDtoImpl>
    implements _$$KycDtoImplCopyWith<$Res> {
  __$$KycDtoImplCopyWithImpl(
      _$KycDtoImpl _value, $Res Function(_$KycDtoImpl) _then)
      : super(_value, _then);

  /// Create a copy of KycDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? name = null,
    Object? tier = null,
    Object? dailyLimit = null,
    Object? singleCredit = null,
    Object? singleDebit = null,
    Object? maxBalance = null,
    Object? requirements = null,
    Object? benefits = null,
  }) {
    return _then(_$KycDtoImpl(
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      tier: null == tier
          ? _value.tier
          : tier // ignore: cast_nullable_to_non_nullable
              as String,
      dailyLimit: null == dailyLimit
          ? _value.dailyLimit
          : dailyLimit // ignore: cast_nullable_to_non_nullable
              as int,
      singleCredit: null == singleCredit
          ? _value.singleCredit
          : singleCredit // ignore: cast_nullable_to_non_nullable
              as int,
      singleDebit: null == singleDebit
          ? _value.singleDebit
          : singleDebit // ignore: cast_nullable_to_non_nullable
              as int,
      maxBalance: null == maxBalance
          ? _value.maxBalance
          : maxBalance // ignore: cast_nullable_to_non_nullable
              as int,
      requirements: null == requirements
          ? _value.requirements
          : requirements // ignore: cast_nullable_to_non_nullable
              as String,
      benefits: null == benefits
          ? _value.benefits
          : benefits // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$KycDtoImpl implements _KycDto {
  _$KycDtoImpl(
      {this.name = '',
      this.tier = '',
      this.dailyLimit = 0,
      this.singleCredit = 0,
      this.singleDebit = 0,
      this.maxBalance = 0,
      this.requirements = '',
      this.benefits = ''});

  factory _$KycDtoImpl.fromJson(Map<String, dynamic> json) =>
      _$$KycDtoImplFromJson(json);

  @override
  @JsonKey()
  final String name;
  @override
  @JsonKey()
  final String tier;
  @override
  @JsonKey()
  final int dailyLimit;
  @override
  @JsonKey()
  final int singleCredit;
  @override
  @JsonKey()
  final int singleDebit;
  @override
  @JsonKey()
  final int maxBalance;
  @override
  @JsonKey()
  final String requirements;
  @override
  @JsonKey()
  final String benefits;

  @override
  String toString() {
    return 'KycDto(name: $name, tier: $tier, dailyLimit: $dailyLimit, singleCredit: $singleCredit, singleDebit: $singleDebit, maxBalance: $maxBalance, requirements: $requirements, benefits: $benefits)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$KycDtoImpl &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.tier, tier) || other.tier == tier) &&
            (identical(other.dailyLimit, dailyLimit) ||
                other.dailyLimit == dailyLimit) &&
            (identical(other.singleCredit, singleCredit) ||
                other.singleCredit == singleCredit) &&
            (identical(other.singleDebit, singleDebit) ||
                other.singleDebit == singleDebit) &&
            (identical(other.maxBalance, maxBalance) ||
                other.maxBalance == maxBalance) &&
            (identical(other.requirements, requirements) ||
                other.requirements == requirements) &&
            (identical(other.benefits, benefits) ||
                other.benefits == benefits));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, name, tier, dailyLimit,
      singleCredit, singleDebit, maxBalance, requirements, benefits);

  /// Create a copy of KycDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$KycDtoImplCopyWith<_$KycDtoImpl> get copyWith =>
      __$$KycDtoImplCopyWithImpl<_$KycDtoImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$KycDtoImplToJson(
      this,
    );
  }
}

abstract class _KycDto implements KycDto {
  factory _KycDto(
      {final String name,
      final String tier,
      final int dailyLimit,
      final int singleCredit,
      final int singleDebit,
      final int maxBalance,
      final String requirements,
      final String benefits}) = _$KycDtoImpl;

  factory _KycDto.fromJson(Map<String, dynamic> json) = _$KycDtoImpl.fromJson;

  @override
  String get name;
  @override
  String get tier;
  @override
  int get dailyLimit;
  @override
  int get singleCredit;
  @override
  int get singleDebit;
  @override
  int get maxBalance;
  @override
  String get requirements;
  @override
  String get benefits;

  /// Create a copy of KycDto
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$KycDtoImplCopyWith<_$KycDtoImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
