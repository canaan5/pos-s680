// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'loading.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$LoadingModel {
  bool get loading => throw _privateConstructorUsedError;
  String get message => throw _privateConstructorUsedError;
  bool get isDialogOpen => throw _privateConstructorUsedError;
  bool get countdownActive => throw _privateConstructorUsedError;
  int get secondsRemaining => throw _privateConstructorUsedError;

  @JsonKey(ignore: true)
  $LoadingModelCopyWith<LoadingModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $LoadingModelCopyWith<$Res> {
  factory $LoadingModelCopyWith(
          LoadingModel value, $Res Function(LoadingModel) then) =
      _$LoadingModelCopyWithImpl<$Res, LoadingModel>;
  @useResult
  $Res call(
      {bool loading,
      String message,
      bool isDialogOpen,
      bool countdownActive,
      int secondsRemaining});
}

/// @nodoc
class _$LoadingModelCopyWithImpl<$Res, $Val extends LoadingModel>
    implements $LoadingModelCopyWith<$Res> {
  _$LoadingModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? loading = null,
    Object? message = null,
    Object? isDialogOpen = null,
    Object? countdownActive = null,
    Object? secondsRemaining = null,
  }) {
    return _then(_value.copyWith(
      loading: null == loading
          ? _value.loading
          : loading // ignore: cast_nullable_to_non_nullable
              as bool,
      message: null == message
          ? _value.message
          : message // ignore: cast_nullable_to_non_nullable
              as String,
      isDialogOpen: null == isDialogOpen
          ? _value.isDialogOpen
          : isDialogOpen // ignore: cast_nullable_to_non_nullable
              as bool,
      countdownActive: null == countdownActive
          ? _value.countdownActive
          : countdownActive // ignore: cast_nullable_to_non_nullable
              as bool,
      secondsRemaining: null == secondsRemaining
          ? _value.secondsRemaining
          : secondsRemaining // ignore: cast_nullable_to_non_nullable
              as int,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$LoadingModelImplCopyWith<$Res>
    implements $LoadingModelCopyWith<$Res> {
  factory _$$LoadingModelImplCopyWith(
          _$LoadingModelImpl value, $Res Function(_$LoadingModelImpl) then) =
      __$$LoadingModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {bool loading,
      String message,
      bool isDialogOpen,
      bool countdownActive,
      int secondsRemaining});
}

/// @nodoc
class __$$LoadingModelImplCopyWithImpl<$Res>
    extends _$LoadingModelCopyWithImpl<$Res, _$LoadingModelImpl>
    implements _$$LoadingModelImplCopyWith<$Res> {
  __$$LoadingModelImplCopyWithImpl(
      _$LoadingModelImpl _value, $Res Function(_$LoadingModelImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? loading = null,
    Object? message = null,
    Object? isDialogOpen = null,
    Object? countdownActive = null,
    Object? secondsRemaining = null,
  }) {
    return _then(_$LoadingModelImpl(
      loading: null == loading
          ? _value.loading
          : loading // ignore: cast_nullable_to_non_nullable
              as bool,
      message: null == message
          ? _value.message
          : message // ignore: cast_nullable_to_non_nullable
              as String,
      isDialogOpen: null == isDialogOpen
          ? _value.isDialogOpen
          : isDialogOpen // ignore: cast_nullable_to_non_nullable
              as bool,
      countdownActive: null == countdownActive
          ? _value.countdownActive
          : countdownActive // ignore: cast_nullable_to_non_nullable
              as bool,
      secondsRemaining: null == secondsRemaining
          ? _value.secondsRemaining
          : secondsRemaining // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc

class _$LoadingModelImpl implements _LoadingModel {
  _$LoadingModelImpl(
      {required this.loading,
      required this.message,
      this.isDialogOpen = false,
      this.countdownActive = false,
      this.secondsRemaining = 0});

  @override
  final bool loading;
  @override
  final String message;
  @override
  @JsonKey()
  final bool isDialogOpen;
  @override
  @JsonKey()
  final bool countdownActive;
  @override
  @JsonKey()
  final int secondsRemaining;

  @override
  String toString() {
    return 'LoadingModel(loading: $loading, message: $message, isDialogOpen: $isDialogOpen, countdownActive: $countdownActive, secondsRemaining: $secondsRemaining)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$LoadingModelImpl &&
            (identical(other.loading, loading) || other.loading == loading) &&
            (identical(other.message, message) || other.message == message) &&
            (identical(other.isDialogOpen, isDialogOpen) ||
                other.isDialogOpen == isDialogOpen) &&
            (identical(other.countdownActive, countdownActive) ||
                other.countdownActive == countdownActive) &&
            (identical(other.secondsRemaining, secondsRemaining) ||
                other.secondsRemaining == secondsRemaining));
  }

  @override
  int get hashCode => Object.hash(runtimeType, loading, message, isDialogOpen,
      countdownActive, secondsRemaining);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$LoadingModelImplCopyWith<_$LoadingModelImpl> get copyWith =>
      __$$LoadingModelImplCopyWithImpl<_$LoadingModelImpl>(this, _$identity);
}

abstract class _LoadingModel implements LoadingModel {
  factory _LoadingModel(
      {required final bool loading,
      required final String message,
      final bool isDialogOpen,
      final bool countdownActive,
      final int secondsRemaining}) = _$LoadingModelImpl;

  @override
  bool get loading;
  @override
  String get message;
  @override
  bool get isDialogOpen;
  @override
  bool get countdownActive;
  @override
  int get secondsRemaining;
  @override
  @JsonKey(ignore: true)
  _$$LoadingModelImplCopyWith<_$LoadingModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
