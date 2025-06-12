// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'fee.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

FeeModel _$FeeModelFromJson(Map<String, dynamic> json) {
  return _FeeModel.fromJson(json);
}

/// @nodoc
mixin _$FeeModel {
  String get service => throw _privateConstructorUsedError;
  double get amount => throw _privateConstructorUsedError;
  String get amountType => throw _privateConstructorUsedError;
  double get cap => throw _privateConstructorUsedError;
  double get minAmount => throw _privateConstructorUsedError;
  double get maxAmount => throw _privateConstructorUsedError;

  /// Serializes this FeeModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of FeeModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $FeeModelCopyWith<FeeModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $FeeModelCopyWith<$Res> {
  factory $FeeModelCopyWith(FeeModel value, $Res Function(FeeModel) then) =
      _$FeeModelCopyWithImpl<$Res, FeeModel>;
  @useResult
  $Res call(
      {String service,
      double amount,
      String amountType,
      double cap,
      double minAmount,
      double maxAmount});
}

/// @nodoc
class _$FeeModelCopyWithImpl<$Res, $Val extends FeeModel>
    implements $FeeModelCopyWith<$Res> {
  _$FeeModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of FeeModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? service = null,
    Object? amount = null,
    Object? amountType = null,
    Object? cap = null,
    Object? minAmount = null,
    Object? maxAmount = null,
  }) {
    return _then(_value.copyWith(
      service: null == service
          ? _value.service
          : service // ignore: cast_nullable_to_non_nullable
              as String,
      amount: null == amount
          ? _value.amount
          : amount // ignore: cast_nullable_to_non_nullable
              as double,
      amountType: null == amountType
          ? _value.amountType
          : amountType // ignore: cast_nullable_to_non_nullable
              as String,
      cap: null == cap
          ? _value.cap
          : cap // ignore: cast_nullable_to_non_nullable
              as double,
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
abstract class _$$FeeModelImplCopyWith<$Res>
    implements $FeeModelCopyWith<$Res> {
  factory _$$FeeModelImplCopyWith(
          _$FeeModelImpl value, $Res Function(_$FeeModelImpl) then) =
      __$$FeeModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String service,
      double amount,
      String amountType,
      double cap,
      double minAmount,
      double maxAmount});
}

/// @nodoc
class __$$FeeModelImplCopyWithImpl<$Res>
    extends _$FeeModelCopyWithImpl<$Res, _$FeeModelImpl>
    implements _$$FeeModelImplCopyWith<$Res> {
  __$$FeeModelImplCopyWithImpl(
      _$FeeModelImpl _value, $Res Function(_$FeeModelImpl) _then)
      : super(_value, _then);

  /// Create a copy of FeeModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? service = null,
    Object? amount = null,
    Object? amountType = null,
    Object? cap = null,
    Object? minAmount = null,
    Object? maxAmount = null,
  }) {
    return _then(_$FeeModelImpl(
      service: null == service
          ? _value.service
          : service // ignore: cast_nullable_to_non_nullable
              as String,
      amount: null == amount
          ? _value.amount
          : amount // ignore: cast_nullable_to_non_nullable
              as double,
      amountType: null == amountType
          ? _value.amountType
          : amountType // ignore: cast_nullable_to_non_nullable
              as String,
      cap: null == cap
          ? _value.cap
          : cap // ignore: cast_nullable_to_non_nullable
              as double,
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

@JsonSerializable(fieldRename: FieldRename.snake)
class _$FeeModelImpl implements _FeeModel {
  _$FeeModelImpl(
      {this.service = '',
      this.amount = 0,
      this.amountType = '',
      this.cap = 0,
      this.minAmount = 0,
      this.maxAmount = 0});

  factory _$FeeModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$FeeModelImplFromJson(json);

  @override
  @JsonKey()
  final String service;
  @override
  @JsonKey()
  final double amount;
  @override
  @JsonKey()
  final String amountType;
  @override
  @JsonKey()
  final double cap;
  @override
  @JsonKey()
  final double minAmount;
  @override
  @JsonKey()
  final double maxAmount;

  @override
  String toString() {
    return 'FeeModel(service: $service, amount: $amount, amountType: $amountType, cap: $cap, minAmount: $minAmount, maxAmount: $maxAmount)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$FeeModelImpl &&
            (identical(other.service, service) || other.service == service) &&
            (identical(other.amount, amount) || other.amount == amount) &&
            (identical(other.amountType, amountType) ||
                other.amountType == amountType) &&
            (identical(other.cap, cap) || other.cap == cap) &&
            (identical(other.minAmount, minAmount) ||
                other.minAmount == minAmount) &&
            (identical(other.maxAmount, maxAmount) ||
                other.maxAmount == maxAmount));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType, service, amount, amountType, cap, minAmount, maxAmount);

  /// Create a copy of FeeModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$FeeModelImplCopyWith<_$FeeModelImpl> get copyWith =>
      __$$FeeModelImplCopyWithImpl<_$FeeModelImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$FeeModelImplToJson(
      this,
    );
  }
}

abstract class _FeeModel implements FeeModel {
  factory _FeeModel(
      {final String service,
      final double amount,
      final String amountType,
      final double cap,
      final double minAmount,
      final double maxAmount}) = _$FeeModelImpl;

  factory _FeeModel.fromJson(Map<String, dynamic> json) =
      _$FeeModelImpl.fromJson;

  @override
  String get service;
  @override
  double get amount;
  @override
  String get amountType;
  @override
  double get cap;
  @override
  double get minAmount;
  @override
  double get maxAmount;

  /// Create a copy of FeeModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$FeeModelImplCopyWith<_$FeeModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
