// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'activity.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

ActivityModel _$ActivityModelFromJson(Map<String, dynamic> json) {
  return _ActivityModel.fromJson(json);
}

/// @nodoc
mixin _$ActivityModel {
  @Id(assignable: true)
  int? get id => throw _privateConstructorUsedError;
  bool get loading => throw _privateConstructorUsedError;
  double get balance => throw _privateConstructorUsedError;
  double get credit => throw _privateConstructorUsedError;
  double get debit => throw _privateConstructorUsedError;
  Map<String, dynamic> get chart => throw _privateConstructorUsedError;
  List<WalletTransactionModel> get transactions =>
      throw _privateConstructorUsedError;
  String get filter => throw _privateConstructorUsedError;

  /// Serializes this ActivityModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of ActivityModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ActivityModelCopyWith<ActivityModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ActivityModelCopyWith<$Res> {
  factory $ActivityModelCopyWith(
          ActivityModel value, $Res Function(ActivityModel) then) =
      _$ActivityModelCopyWithImpl<$Res, ActivityModel>;
  @useResult
  $Res call(
      {@Id(assignable: true) int? id,
      bool loading,
      double balance,
      double credit,
      double debit,
      Map<String, dynamic> chart,
      List<WalletTransactionModel> transactions,
      String filter});
}

/// @nodoc
class _$ActivityModelCopyWithImpl<$Res, $Val extends ActivityModel>
    implements $ActivityModelCopyWith<$Res> {
  _$ActivityModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ActivityModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = freezed,
    Object? loading = null,
    Object? balance = null,
    Object? credit = null,
    Object? debit = null,
    Object? chart = null,
    Object? transactions = null,
    Object? filter = null,
  }) {
    return _then(_value.copyWith(
      id: freezed == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as int?,
      loading: null == loading
          ? _value.loading
          : loading // ignore: cast_nullable_to_non_nullable
              as bool,
      balance: null == balance
          ? _value.balance
          : balance // ignore: cast_nullable_to_non_nullable
              as double,
      credit: null == credit
          ? _value.credit
          : credit // ignore: cast_nullable_to_non_nullable
              as double,
      debit: null == debit
          ? _value.debit
          : debit // ignore: cast_nullable_to_non_nullable
              as double,
      chart: null == chart
          ? _value.chart
          : chart // ignore: cast_nullable_to_non_nullable
              as Map<String, dynamic>,
      transactions: null == transactions
          ? _value.transactions
          : transactions // ignore: cast_nullable_to_non_nullable
              as List<WalletTransactionModel>,
      filter: null == filter
          ? _value.filter
          : filter // ignore: cast_nullable_to_non_nullable
              as String,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$ActivityModelImplCopyWith<$Res>
    implements $ActivityModelCopyWith<$Res> {
  factory _$$ActivityModelImplCopyWith(
          _$ActivityModelImpl value, $Res Function(_$ActivityModelImpl) then) =
      __$$ActivityModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {@Id(assignable: true) int? id,
      bool loading,
      double balance,
      double credit,
      double debit,
      Map<String, dynamic> chart,
      List<WalletTransactionModel> transactions,
      String filter});
}

/// @nodoc
class __$$ActivityModelImplCopyWithImpl<$Res>
    extends _$ActivityModelCopyWithImpl<$Res, _$ActivityModelImpl>
    implements _$$ActivityModelImplCopyWith<$Res> {
  __$$ActivityModelImplCopyWithImpl(
      _$ActivityModelImpl _value, $Res Function(_$ActivityModelImpl) _then)
      : super(_value, _then);

  /// Create a copy of ActivityModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = freezed,
    Object? loading = null,
    Object? balance = null,
    Object? credit = null,
    Object? debit = null,
    Object? chart = null,
    Object? transactions = null,
    Object? filter = null,
  }) {
    return _then(_$ActivityModelImpl(
      id: freezed == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as int?,
      loading: null == loading
          ? _value.loading
          : loading // ignore: cast_nullable_to_non_nullable
              as bool,
      balance: null == balance
          ? _value.balance
          : balance // ignore: cast_nullable_to_non_nullable
              as double,
      credit: null == credit
          ? _value.credit
          : credit // ignore: cast_nullable_to_non_nullable
              as double,
      debit: null == debit
          ? _value.debit
          : debit // ignore: cast_nullable_to_non_nullable
              as double,
      chart: null == chart
          ? _value._chart
          : chart // ignore: cast_nullable_to_non_nullable
              as Map<String, dynamic>,
      transactions: null == transactions
          ? _value._transactions
          : transactions // ignore: cast_nullable_to_non_nullable
              as List<WalletTransactionModel>,
      filter: null == filter
          ? _value.filter
          : filter // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc
@JsonSerializable()
@Entity(realClass: ActivityModel)
class _$ActivityModelImpl implements _ActivityModel {
  _$ActivityModelImpl(
      {@Id(assignable: true) this.id,
      this.loading = true,
      this.balance = 0,
      this.credit = 0,
      this.debit = 0,
      final Map<String, dynamic> chart = const {},
      final List<WalletTransactionModel> transactions = const [],
      this.filter = 'This Month'})
      : _chart = chart,
        _transactions = transactions;

  factory _$ActivityModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$ActivityModelImplFromJson(json);

  @override
  @Id(assignable: true)
  final int? id;
  @override
  @JsonKey()
  final bool loading;
  @override
  @JsonKey()
  final double balance;
  @override
  @JsonKey()
  final double credit;
  @override
  @JsonKey()
  final double debit;
  final Map<String, dynamic> _chart;
  @override
  @JsonKey()
  Map<String, dynamic> get chart {
    if (_chart is EqualUnmodifiableMapView) return _chart;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(_chart);
  }

  final List<WalletTransactionModel> _transactions;
  @override
  @JsonKey()
  List<WalletTransactionModel> get transactions {
    if (_transactions is EqualUnmodifiableListView) return _transactions;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_transactions);
  }

  @override
  @JsonKey()
  final String filter;

  @override
  String toString() {
    return 'ActivityModel(id: $id, loading: $loading, balance: $balance, credit: $credit, debit: $debit, chart: $chart, transactions: $transactions, filter: $filter)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ActivityModelImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.loading, loading) || other.loading == loading) &&
            (identical(other.balance, balance) || other.balance == balance) &&
            (identical(other.credit, credit) || other.credit == credit) &&
            (identical(other.debit, debit) || other.debit == debit) &&
            const DeepCollectionEquality().equals(other._chart, _chart) &&
            const DeepCollectionEquality()
                .equals(other._transactions, _transactions) &&
            (identical(other.filter, filter) || other.filter == filter));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      loading,
      balance,
      credit,
      debit,
      const DeepCollectionEquality().hash(_chart),
      const DeepCollectionEquality().hash(_transactions),
      filter);

  /// Create a copy of ActivityModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ActivityModelImplCopyWith<_$ActivityModelImpl> get copyWith =>
      __$$ActivityModelImplCopyWithImpl<_$ActivityModelImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$ActivityModelImplToJson(
      this,
    );
  }
}

abstract class _ActivityModel implements ActivityModel {
  factory _ActivityModel(
      {@Id(assignable: true) final int? id,
      final bool loading,
      final double balance,
      final double credit,
      final double debit,
      final Map<String, dynamic> chart,
      final List<WalletTransactionModel> transactions,
      final String filter}) = _$ActivityModelImpl;

  factory _ActivityModel.fromJson(Map<String, dynamic> json) =
      _$ActivityModelImpl.fromJson;

  @override
  @Id(assignable: true)
  int? get id;
  @override
  bool get loading;
  @override
  double get balance;
  @override
  double get credit;
  @override
  double get debit;
  @override
  Map<String, dynamic> get chart;
  @override
  List<WalletTransactionModel> get transactions;
  @override
  String get filter;

  /// Create a copy of ActivityModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ActivityModelImplCopyWith<_$ActivityModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
