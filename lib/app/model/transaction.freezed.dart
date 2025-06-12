// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'transaction.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

TransactionModel _$TransactionModelFromJson(Map<String, dynamic> json) {
  return _TransactionModel.fromJson(json);
}

/// @nodoc
mixin _$TransactionModel {
  ServiceModel get service => throw _privateConstructorUsedError;
  String get provider => throw _privateConstructorUsedError;
  double get amount => throw _privateConstructorUsedError;
  double get charge => throw _privateConstructorUsedError;
  double get totalAmount => throw _privateConstructorUsedError;
  String get reference => throw _privateConstructorUsedError;
  String get stan => throw _privateConstructorUsedError;
  String get status => throw _privateConstructorUsedError;
  String get info => throw _privateConstructorUsedError;
  String get recipient => throw _privateConstructorUsedError;
  String get bankName => throw _privateConstructorUsedError;
  String get accountName => throw _privateConstructorUsedError;
  String get address => throw _privateConstructorUsedError;
  String get powerToken => throw _privateConstructorUsedError;
  Map<String, dynamic> get meta => throw _privateConstructorUsedError;
  String get createdAt => throw _privateConstructorUsedError;
  String get responseCode => throw _privateConstructorUsedError;
  String get responseMsg => throw _privateConstructorUsedError;

  /// Serializes this TransactionModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of TransactionModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $TransactionModelCopyWith<TransactionModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $TransactionModelCopyWith<$Res> {
  factory $TransactionModelCopyWith(
          TransactionModel value, $Res Function(TransactionModel) then) =
      _$TransactionModelCopyWithImpl<$Res, TransactionModel>;
  @useResult
  $Res call(
      {ServiceModel service,
      String provider,
      double amount,
      double charge,
      double totalAmount,
      String reference,
      String stan,
      String status,
      String info,
      String recipient,
      String bankName,
      String accountName,
      String address,
      String powerToken,
      Map<String, dynamic> meta,
      String createdAt,
      String responseCode,
      String responseMsg});

  $ServiceModelCopyWith<$Res> get service;
}

/// @nodoc
class _$TransactionModelCopyWithImpl<$Res, $Val extends TransactionModel>
    implements $TransactionModelCopyWith<$Res> {
  _$TransactionModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of TransactionModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? service = null,
    Object? provider = null,
    Object? amount = null,
    Object? charge = null,
    Object? totalAmount = null,
    Object? reference = null,
    Object? stan = null,
    Object? status = null,
    Object? info = null,
    Object? recipient = null,
    Object? bankName = null,
    Object? accountName = null,
    Object? address = null,
    Object? powerToken = null,
    Object? meta = null,
    Object? createdAt = null,
    Object? responseCode = null,
    Object? responseMsg = null,
  }) {
    return _then(_value.copyWith(
      service: null == service
          ? _value.service
          : service // ignore: cast_nullable_to_non_nullable
              as ServiceModel,
      provider: null == provider
          ? _value.provider
          : provider // ignore: cast_nullable_to_non_nullable
              as String,
      amount: null == amount
          ? _value.amount
          : amount // ignore: cast_nullable_to_non_nullable
              as double,
      charge: null == charge
          ? _value.charge
          : charge // ignore: cast_nullable_to_non_nullable
              as double,
      totalAmount: null == totalAmount
          ? _value.totalAmount
          : totalAmount // ignore: cast_nullable_to_non_nullable
              as double,
      reference: null == reference
          ? _value.reference
          : reference // ignore: cast_nullable_to_non_nullable
              as String,
      stan: null == stan
          ? _value.stan
          : stan // ignore: cast_nullable_to_non_nullable
              as String,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as String,
      info: null == info
          ? _value.info
          : info // ignore: cast_nullable_to_non_nullable
              as String,
      recipient: null == recipient
          ? _value.recipient
          : recipient // ignore: cast_nullable_to_non_nullable
              as String,
      bankName: null == bankName
          ? _value.bankName
          : bankName // ignore: cast_nullable_to_non_nullable
              as String,
      accountName: null == accountName
          ? _value.accountName
          : accountName // ignore: cast_nullable_to_non_nullable
              as String,
      address: null == address
          ? _value.address
          : address // ignore: cast_nullable_to_non_nullable
              as String,
      powerToken: null == powerToken
          ? _value.powerToken
          : powerToken // ignore: cast_nullable_to_non_nullable
              as String,
      meta: null == meta
          ? _value.meta
          : meta // ignore: cast_nullable_to_non_nullable
              as Map<String, dynamic>,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as String,
      responseCode: null == responseCode
          ? _value.responseCode
          : responseCode // ignore: cast_nullable_to_non_nullable
              as String,
      responseMsg: null == responseMsg
          ? _value.responseMsg
          : responseMsg // ignore: cast_nullable_to_non_nullable
              as String,
    ) as $Val);
  }

  /// Create a copy of TransactionModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $ServiceModelCopyWith<$Res> get service {
    return $ServiceModelCopyWith<$Res>(_value.service, (value) {
      return _then(_value.copyWith(service: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$TransactionModelImplCopyWith<$Res>
    implements $TransactionModelCopyWith<$Res> {
  factory _$$TransactionModelImplCopyWith(_$TransactionModelImpl value,
          $Res Function(_$TransactionModelImpl) then) =
      __$$TransactionModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {ServiceModel service,
      String provider,
      double amount,
      double charge,
      double totalAmount,
      String reference,
      String stan,
      String status,
      String info,
      String recipient,
      String bankName,
      String accountName,
      String address,
      String powerToken,
      Map<String, dynamic> meta,
      String createdAt,
      String responseCode,
      String responseMsg});

  @override
  $ServiceModelCopyWith<$Res> get service;
}

/// @nodoc
class __$$TransactionModelImplCopyWithImpl<$Res>
    extends _$TransactionModelCopyWithImpl<$Res, _$TransactionModelImpl>
    implements _$$TransactionModelImplCopyWith<$Res> {
  __$$TransactionModelImplCopyWithImpl(_$TransactionModelImpl _value,
      $Res Function(_$TransactionModelImpl) _then)
      : super(_value, _then);

  /// Create a copy of TransactionModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? service = null,
    Object? provider = null,
    Object? amount = null,
    Object? charge = null,
    Object? totalAmount = null,
    Object? reference = null,
    Object? stan = null,
    Object? status = null,
    Object? info = null,
    Object? recipient = null,
    Object? bankName = null,
    Object? accountName = null,
    Object? address = null,
    Object? powerToken = null,
    Object? meta = null,
    Object? createdAt = null,
    Object? responseCode = null,
    Object? responseMsg = null,
  }) {
    return _then(_$TransactionModelImpl(
      service: null == service
          ? _value.service
          : service // ignore: cast_nullable_to_non_nullable
              as ServiceModel,
      provider: null == provider
          ? _value.provider
          : provider // ignore: cast_nullable_to_non_nullable
              as String,
      amount: null == amount
          ? _value.amount
          : amount // ignore: cast_nullable_to_non_nullable
              as double,
      charge: null == charge
          ? _value.charge
          : charge // ignore: cast_nullable_to_non_nullable
              as double,
      totalAmount: null == totalAmount
          ? _value.totalAmount
          : totalAmount // ignore: cast_nullable_to_non_nullable
              as double,
      reference: null == reference
          ? _value.reference
          : reference // ignore: cast_nullable_to_non_nullable
              as String,
      stan: null == stan
          ? _value.stan
          : stan // ignore: cast_nullable_to_non_nullable
              as String,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as String,
      info: null == info
          ? _value.info
          : info // ignore: cast_nullable_to_non_nullable
              as String,
      recipient: null == recipient
          ? _value.recipient
          : recipient // ignore: cast_nullable_to_non_nullable
              as String,
      bankName: null == bankName
          ? _value.bankName
          : bankName // ignore: cast_nullable_to_non_nullable
              as String,
      accountName: null == accountName
          ? _value.accountName
          : accountName // ignore: cast_nullable_to_non_nullable
              as String,
      address: null == address
          ? _value.address
          : address // ignore: cast_nullable_to_non_nullable
              as String,
      powerToken: null == powerToken
          ? _value.powerToken
          : powerToken // ignore: cast_nullable_to_non_nullable
              as String,
      meta: null == meta
          ? _value._meta
          : meta // ignore: cast_nullable_to_non_nullable
              as Map<String, dynamic>,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as String,
      responseCode: null == responseCode
          ? _value.responseCode
          : responseCode // ignore: cast_nullable_to_non_nullable
              as String,
      responseMsg: null == responseMsg
          ? _value.responseMsg
          : responseMsg // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _$TransactionModelImpl implements _TransactionModel {
  _$TransactionModelImpl(
      {required this.service,
      this.provider = '',
      this.amount = 0,
      this.charge = 0,
      this.totalAmount = 0,
      this.reference = '',
      this.stan = '',
      this.status = '',
      this.info = '',
      this.recipient = '',
      this.bankName = '',
      this.accountName = '',
      this.address = '',
      this.powerToken = '',
      final Map<String, dynamic> meta = const {},
      this.createdAt = '',
      this.responseCode = '',
      this.responseMsg = ''})
      : _meta = meta;

  factory _$TransactionModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$TransactionModelImplFromJson(json);

  @override
  final ServiceModel service;
  @override
  @JsonKey()
  final String provider;
  @override
  @JsonKey()
  final double amount;
  @override
  @JsonKey()
  final double charge;
  @override
  @JsonKey()
  final double totalAmount;
  @override
  @JsonKey()
  final String reference;
  @override
  @JsonKey()
  final String stan;
  @override
  @JsonKey()
  final String status;
  @override
  @JsonKey()
  final String info;
  @override
  @JsonKey()
  final String recipient;
  @override
  @JsonKey()
  final String bankName;
  @override
  @JsonKey()
  final String accountName;
  @override
  @JsonKey()
  final String address;
  @override
  @JsonKey()
  final String powerToken;
  final Map<String, dynamic> _meta;
  @override
  @JsonKey()
  Map<String, dynamic> get meta {
    if (_meta is EqualUnmodifiableMapView) return _meta;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(_meta);
  }

  @override
  @JsonKey()
  final String createdAt;
  @override
  @JsonKey()
  final String responseCode;
  @override
  @JsonKey()
  final String responseMsg;

  @override
  String toString() {
    return 'TransactionModel(service: $service, provider: $provider, amount: $amount, charge: $charge, totalAmount: $totalAmount, reference: $reference, stan: $stan, status: $status, info: $info, recipient: $recipient, bankName: $bankName, accountName: $accountName, address: $address, powerToken: $powerToken, meta: $meta, createdAt: $createdAt, responseCode: $responseCode, responseMsg: $responseMsg)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$TransactionModelImpl &&
            (identical(other.service, service) || other.service == service) &&
            (identical(other.provider, provider) ||
                other.provider == provider) &&
            (identical(other.amount, amount) || other.amount == amount) &&
            (identical(other.charge, charge) || other.charge == charge) &&
            (identical(other.totalAmount, totalAmount) ||
                other.totalAmount == totalAmount) &&
            (identical(other.reference, reference) ||
                other.reference == reference) &&
            (identical(other.stan, stan) || other.stan == stan) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.info, info) || other.info == info) &&
            (identical(other.recipient, recipient) ||
                other.recipient == recipient) &&
            (identical(other.bankName, bankName) ||
                other.bankName == bankName) &&
            (identical(other.accountName, accountName) ||
                other.accountName == accountName) &&
            (identical(other.address, address) || other.address == address) &&
            (identical(other.powerToken, powerToken) ||
                other.powerToken == powerToken) &&
            const DeepCollectionEquality().equals(other._meta, _meta) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.responseCode, responseCode) ||
                other.responseCode == responseCode) &&
            (identical(other.responseMsg, responseMsg) ||
                other.responseMsg == responseMsg));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      service,
      provider,
      amount,
      charge,
      totalAmount,
      reference,
      stan,
      status,
      info,
      recipient,
      bankName,
      accountName,
      address,
      powerToken,
      const DeepCollectionEquality().hash(_meta),
      createdAt,
      responseCode,
      responseMsg);

  /// Create a copy of TransactionModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$TransactionModelImplCopyWith<_$TransactionModelImpl> get copyWith =>
      __$$TransactionModelImplCopyWithImpl<_$TransactionModelImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$TransactionModelImplToJson(
      this,
    );
  }
}

abstract class _TransactionModel implements TransactionModel {
  factory _TransactionModel(
      {required final ServiceModel service,
      final String provider,
      final double amount,
      final double charge,
      final double totalAmount,
      final String reference,
      final String stan,
      final String status,
      final String info,
      final String recipient,
      final String bankName,
      final String accountName,
      final String address,
      final String powerToken,
      final Map<String, dynamic> meta,
      final String createdAt,
      final String responseCode,
      final String responseMsg}) = _$TransactionModelImpl;

  factory _TransactionModel.fromJson(Map<String, dynamic> json) =
      _$TransactionModelImpl.fromJson;

  @override
  ServiceModel get service;
  @override
  String get provider;
  @override
  double get amount;
  @override
  double get charge;
  @override
  double get totalAmount;
  @override
  String get reference;
  @override
  String get stan;
  @override
  String get status;
  @override
  String get info;
  @override
  String get recipient;
  @override
  String get bankName;
  @override
  String get accountName;
  @override
  String get address;
  @override
  String get powerToken;
  @override
  Map<String, dynamic> get meta;
  @override
  String get createdAt;
  @override
  String get responseCode;
  @override
  String get responseMsg;

  /// Create a copy of TransactionModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$TransactionModelImplCopyWith<_$TransactionModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
