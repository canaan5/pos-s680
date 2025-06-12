// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'payment.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

PaymentModel _$PaymentModelFromJson(Map<String, dynamic> json) {
  return _PaymentModel.fromJson(json);
}

/// @nodoc
mixin _$PaymentModel {
  String get service => throw _privateConstructorUsedError;
  String get serviceId => throw _privateConstructorUsedError;
  String get provider => throw _privateConstructorUsedError;
  String get providerLogo => throw _privateConstructorUsedError;
  String get recipient => throw _privateConstructorUsedError;
  String get type => throw _privateConstructorUsedError;
  double get amount => throw _privateConstructorUsedError;
  List<FeeModel> get fees => throw _privateConstructorUsedError;
  num get fee => throw _privateConstructorUsedError;
  String get code => throw _privateConstructorUsedError;
  String get phone => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  String get accountNumber => throw _privateConstructorUsedError;
  String get accountName => throw _privateConstructorUsedError;
  String get bank => throw _privateConstructorUsedError;
  String get bankCode => throw _privateConstructorUsedError;
  String get address => throw _privateConstructorUsedError;
  String get narration => throw _privateConstructorUsedError;
  String get latitude => throw _privateConstructorUsedError;
  String get longitude => throw _privateConstructorUsedError;
  dynamic get paymentData => throw _privateConstructorUsedError;
  bool get saveBeneficiary => throw _privateConstructorUsedError;
  Map<String, dynamic> get package => throw _privateConstructorUsedError;

  /// Serializes this PaymentModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of PaymentModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $PaymentModelCopyWith<PaymentModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $PaymentModelCopyWith<$Res> {
  factory $PaymentModelCopyWith(
          PaymentModel value, $Res Function(PaymentModel) then) =
      _$PaymentModelCopyWithImpl<$Res, PaymentModel>;
  @useResult
  $Res call(
      {String service,
      String serviceId,
      String provider,
      String providerLogo,
      String recipient,
      String type,
      double amount,
      List<FeeModel> fees,
      num fee,
      String code,
      String phone,
      String name,
      String accountNumber,
      String accountName,
      String bank,
      String bankCode,
      String address,
      String narration,
      String latitude,
      String longitude,
      dynamic paymentData,
      bool saveBeneficiary,
      Map<String, dynamic> package});
}

/// @nodoc
class _$PaymentModelCopyWithImpl<$Res, $Val extends PaymentModel>
    implements $PaymentModelCopyWith<$Res> {
  _$PaymentModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of PaymentModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? service = null,
    Object? serviceId = null,
    Object? provider = null,
    Object? providerLogo = null,
    Object? recipient = null,
    Object? type = null,
    Object? amount = null,
    Object? fees = null,
    Object? fee = null,
    Object? code = null,
    Object? phone = null,
    Object? name = null,
    Object? accountNumber = null,
    Object? accountName = null,
    Object? bank = null,
    Object? bankCode = null,
    Object? address = null,
    Object? narration = null,
    Object? latitude = null,
    Object? longitude = null,
    Object? paymentData = freezed,
    Object? saveBeneficiary = null,
    Object? package = null,
  }) {
    return _then(_value.copyWith(
      service: null == service
          ? _value.service
          : service // ignore: cast_nullable_to_non_nullable
              as String,
      serviceId: null == serviceId
          ? _value.serviceId
          : serviceId // ignore: cast_nullable_to_non_nullable
              as String,
      provider: null == provider
          ? _value.provider
          : provider // ignore: cast_nullable_to_non_nullable
              as String,
      providerLogo: null == providerLogo
          ? _value.providerLogo
          : providerLogo // ignore: cast_nullable_to_non_nullable
              as String,
      recipient: null == recipient
          ? _value.recipient
          : recipient // ignore: cast_nullable_to_non_nullable
              as String,
      type: null == type
          ? _value.type
          : type // ignore: cast_nullable_to_non_nullable
              as String,
      amount: null == amount
          ? _value.amount
          : amount // ignore: cast_nullable_to_non_nullable
              as double,
      fees: null == fees
          ? _value.fees
          : fees // ignore: cast_nullable_to_non_nullable
              as List<FeeModel>,
      fee: null == fee
          ? _value.fee
          : fee // ignore: cast_nullable_to_non_nullable
              as num,
      code: null == code
          ? _value.code
          : code // ignore: cast_nullable_to_non_nullable
              as String,
      phone: null == phone
          ? _value.phone
          : phone // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      accountNumber: null == accountNumber
          ? _value.accountNumber
          : accountNumber // ignore: cast_nullable_to_non_nullable
              as String,
      accountName: null == accountName
          ? _value.accountName
          : accountName // ignore: cast_nullable_to_non_nullable
              as String,
      bank: null == bank
          ? _value.bank
          : bank // ignore: cast_nullable_to_non_nullable
              as String,
      bankCode: null == bankCode
          ? _value.bankCode
          : bankCode // ignore: cast_nullable_to_non_nullable
              as String,
      address: null == address
          ? _value.address
          : address // ignore: cast_nullable_to_non_nullable
              as String,
      narration: null == narration
          ? _value.narration
          : narration // ignore: cast_nullable_to_non_nullable
              as String,
      latitude: null == latitude
          ? _value.latitude
          : latitude // ignore: cast_nullable_to_non_nullable
              as String,
      longitude: null == longitude
          ? _value.longitude
          : longitude // ignore: cast_nullable_to_non_nullable
              as String,
      paymentData: freezed == paymentData
          ? _value.paymentData
          : paymentData // ignore: cast_nullable_to_non_nullable
              as dynamic,
      saveBeneficiary: null == saveBeneficiary
          ? _value.saveBeneficiary
          : saveBeneficiary // ignore: cast_nullable_to_non_nullable
              as bool,
      package: null == package
          ? _value.package
          : package // ignore: cast_nullable_to_non_nullable
              as Map<String, dynamic>,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$PaymentModelImplCopyWith<$Res>
    implements $PaymentModelCopyWith<$Res> {
  factory _$$PaymentModelImplCopyWith(
          _$PaymentModelImpl value, $Res Function(_$PaymentModelImpl) then) =
      __$$PaymentModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String service,
      String serviceId,
      String provider,
      String providerLogo,
      String recipient,
      String type,
      double amount,
      List<FeeModel> fees,
      num fee,
      String code,
      String phone,
      String name,
      String accountNumber,
      String accountName,
      String bank,
      String bankCode,
      String address,
      String narration,
      String latitude,
      String longitude,
      dynamic paymentData,
      bool saveBeneficiary,
      Map<String, dynamic> package});
}

/// @nodoc
class __$$PaymentModelImplCopyWithImpl<$Res>
    extends _$PaymentModelCopyWithImpl<$Res, _$PaymentModelImpl>
    implements _$$PaymentModelImplCopyWith<$Res> {
  __$$PaymentModelImplCopyWithImpl(
      _$PaymentModelImpl _value, $Res Function(_$PaymentModelImpl) _then)
      : super(_value, _then);

  /// Create a copy of PaymentModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? service = null,
    Object? serviceId = null,
    Object? provider = null,
    Object? providerLogo = null,
    Object? recipient = null,
    Object? type = null,
    Object? amount = null,
    Object? fees = null,
    Object? fee = null,
    Object? code = null,
    Object? phone = null,
    Object? name = null,
    Object? accountNumber = null,
    Object? accountName = null,
    Object? bank = null,
    Object? bankCode = null,
    Object? address = null,
    Object? narration = null,
    Object? latitude = null,
    Object? longitude = null,
    Object? paymentData = freezed,
    Object? saveBeneficiary = null,
    Object? package = null,
  }) {
    return _then(_$PaymentModelImpl(
      service: null == service
          ? _value.service
          : service // ignore: cast_nullable_to_non_nullable
              as String,
      serviceId: null == serviceId
          ? _value.serviceId
          : serviceId // ignore: cast_nullable_to_non_nullable
              as String,
      provider: null == provider
          ? _value.provider
          : provider // ignore: cast_nullable_to_non_nullable
              as String,
      providerLogo: null == providerLogo
          ? _value.providerLogo
          : providerLogo // ignore: cast_nullable_to_non_nullable
              as String,
      recipient: null == recipient
          ? _value.recipient
          : recipient // ignore: cast_nullable_to_non_nullable
              as String,
      type: null == type
          ? _value.type
          : type // ignore: cast_nullable_to_non_nullable
              as String,
      amount: null == amount
          ? _value.amount
          : amount // ignore: cast_nullable_to_non_nullable
              as double,
      fees: null == fees
          ? _value._fees
          : fees // ignore: cast_nullable_to_non_nullable
              as List<FeeModel>,
      fee: null == fee
          ? _value.fee
          : fee // ignore: cast_nullable_to_non_nullable
              as num,
      code: null == code
          ? _value.code
          : code // ignore: cast_nullable_to_non_nullable
              as String,
      phone: null == phone
          ? _value.phone
          : phone // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      accountNumber: null == accountNumber
          ? _value.accountNumber
          : accountNumber // ignore: cast_nullable_to_non_nullable
              as String,
      accountName: null == accountName
          ? _value.accountName
          : accountName // ignore: cast_nullable_to_non_nullable
              as String,
      bank: null == bank
          ? _value.bank
          : bank // ignore: cast_nullable_to_non_nullable
              as String,
      bankCode: null == bankCode
          ? _value.bankCode
          : bankCode // ignore: cast_nullable_to_non_nullable
              as String,
      address: null == address
          ? _value.address
          : address // ignore: cast_nullable_to_non_nullable
              as String,
      narration: null == narration
          ? _value.narration
          : narration // ignore: cast_nullable_to_non_nullable
              as String,
      latitude: null == latitude
          ? _value.latitude
          : latitude // ignore: cast_nullable_to_non_nullable
              as String,
      longitude: null == longitude
          ? _value.longitude
          : longitude // ignore: cast_nullable_to_non_nullable
              as String,
      paymentData: freezed == paymentData
          ? _value.paymentData
          : paymentData // ignore: cast_nullable_to_non_nullable
              as dynamic,
      saveBeneficiary: null == saveBeneficiary
          ? _value.saveBeneficiary
          : saveBeneficiary // ignore: cast_nullable_to_non_nullable
              as bool,
      package: null == package
          ? _value._package
          : package // ignore: cast_nullable_to_non_nullable
              as Map<String, dynamic>,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$PaymentModelImpl implements _PaymentModel {
  _$PaymentModelImpl(
      {this.service = '',
      this.serviceId = '',
      this.provider = '',
      this.providerLogo = '',
      this.recipient = '',
      this.type = 'PREPAID',
      this.amount = 0,
      final List<FeeModel> fees = const [],
      this.fee = 0,
      this.code = '',
      this.phone = '',
      this.name = '',
      this.accountNumber = '',
      this.accountName = '',
      this.bank = '',
      this.bankCode = '',
      this.address = '',
      this.narration = '',
      this.latitude = '',
      this.longitude = '',
      this.paymentData = null,
      this.saveBeneficiary = false,
      final Map<String, dynamic> package = const {}})
      : _fees = fees,
        _package = package;

  factory _$PaymentModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$PaymentModelImplFromJson(json);

  @override
  @JsonKey()
  final String service;
  @override
  @JsonKey()
  final String serviceId;
  @override
  @JsonKey()
  final String provider;
  @override
  @JsonKey()
  final String providerLogo;
  @override
  @JsonKey()
  final String recipient;
  @override
  @JsonKey()
  final String type;
  @override
  @JsonKey()
  final double amount;
  final List<FeeModel> _fees;
  @override
  @JsonKey()
  List<FeeModel> get fees {
    if (_fees is EqualUnmodifiableListView) return _fees;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_fees);
  }

  @override
  @JsonKey()
  final num fee;
  @override
  @JsonKey()
  final String code;
  @override
  @JsonKey()
  final String phone;
  @override
  @JsonKey()
  final String name;
  @override
  @JsonKey()
  final String accountNumber;
  @override
  @JsonKey()
  final String accountName;
  @override
  @JsonKey()
  final String bank;
  @override
  @JsonKey()
  final String bankCode;
  @override
  @JsonKey()
  final String address;
  @override
  @JsonKey()
  final String narration;
  @override
  @JsonKey()
  final String latitude;
  @override
  @JsonKey()
  final String longitude;
  @override
  @JsonKey()
  final dynamic paymentData;
  @override
  @JsonKey()
  final bool saveBeneficiary;
  final Map<String, dynamic> _package;
  @override
  @JsonKey()
  Map<String, dynamic> get package {
    if (_package is EqualUnmodifiableMapView) return _package;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(_package);
  }

  @override
  String toString() {
    return 'PaymentModel(service: $service, serviceId: $serviceId, provider: $provider, providerLogo: $providerLogo, recipient: $recipient, type: $type, amount: $amount, fees: $fees, fee: $fee, code: $code, phone: $phone, name: $name, accountNumber: $accountNumber, accountName: $accountName, bank: $bank, bankCode: $bankCode, address: $address, narration: $narration, latitude: $latitude, longitude: $longitude, paymentData: $paymentData, saveBeneficiary: $saveBeneficiary, package: $package)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$PaymentModelImpl &&
            (identical(other.service, service) || other.service == service) &&
            (identical(other.serviceId, serviceId) ||
                other.serviceId == serviceId) &&
            (identical(other.provider, provider) ||
                other.provider == provider) &&
            (identical(other.providerLogo, providerLogo) ||
                other.providerLogo == providerLogo) &&
            (identical(other.recipient, recipient) ||
                other.recipient == recipient) &&
            (identical(other.type, type) || other.type == type) &&
            (identical(other.amount, amount) || other.amount == amount) &&
            const DeepCollectionEquality().equals(other._fees, _fees) &&
            (identical(other.fee, fee) || other.fee == fee) &&
            (identical(other.code, code) || other.code == code) &&
            (identical(other.phone, phone) || other.phone == phone) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.accountNumber, accountNumber) ||
                other.accountNumber == accountNumber) &&
            (identical(other.accountName, accountName) ||
                other.accountName == accountName) &&
            (identical(other.bank, bank) || other.bank == bank) &&
            (identical(other.bankCode, bankCode) ||
                other.bankCode == bankCode) &&
            (identical(other.address, address) || other.address == address) &&
            (identical(other.narration, narration) ||
                other.narration == narration) &&
            (identical(other.latitude, latitude) ||
                other.latitude == latitude) &&
            (identical(other.longitude, longitude) ||
                other.longitude == longitude) &&
            const DeepCollectionEquality()
                .equals(other.paymentData, paymentData) &&
            (identical(other.saveBeneficiary, saveBeneficiary) ||
                other.saveBeneficiary == saveBeneficiary) &&
            const DeepCollectionEquality().equals(other._package, _package));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hashAll([
        runtimeType,
        service,
        serviceId,
        provider,
        providerLogo,
        recipient,
        type,
        amount,
        const DeepCollectionEquality().hash(_fees),
        fee,
        code,
        phone,
        name,
        accountNumber,
        accountName,
        bank,
        bankCode,
        address,
        narration,
        latitude,
        longitude,
        const DeepCollectionEquality().hash(paymentData),
        saveBeneficiary,
        const DeepCollectionEquality().hash(_package)
      ]);

  /// Create a copy of PaymentModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$PaymentModelImplCopyWith<_$PaymentModelImpl> get copyWith =>
      __$$PaymentModelImplCopyWithImpl<_$PaymentModelImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$PaymentModelImplToJson(
      this,
    );
  }
}

abstract class _PaymentModel implements PaymentModel {
  factory _PaymentModel(
      {final String service,
      final String serviceId,
      final String provider,
      final String providerLogo,
      final String recipient,
      final String type,
      final double amount,
      final List<FeeModel> fees,
      final num fee,
      final String code,
      final String phone,
      final String name,
      final String accountNumber,
      final String accountName,
      final String bank,
      final String bankCode,
      final String address,
      final String narration,
      final String latitude,
      final String longitude,
      final dynamic paymentData,
      final bool saveBeneficiary,
      final Map<String, dynamic> package}) = _$PaymentModelImpl;

  factory _PaymentModel.fromJson(Map<String, dynamic> json) =
      _$PaymentModelImpl.fromJson;

  @override
  String get service;
  @override
  String get serviceId;
  @override
  String get provider;
  @override
  String get providerLogo;
  @override
  String get recipient;
  @override
  String get type;
  @override
  double get amount;
  @override
  List<FeeModel> get fees;
  @override
  num get fee;
  @override
  String get code;
  @override
  String get phone;
  @override
  String get name;
  @override
  String get accountNumber;
  @override
  String get accountName;
  @override
  String get bank;
  @override
  String get bankCode;
  @override
  String get address;
  @override
  String get narration;
  @override
  String get latitude;
  @override
  String get longitude;
  @override
  dynamic get paymentData;
  @override
  bool get saveBeneficiary;
  @override
  Map<String, dynamic> get package;

  /// Create a copy of PaymentModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$PaymentModelImplCopyWith<_$PaymentModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
