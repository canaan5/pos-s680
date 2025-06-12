// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'user.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

UserModel _$UserModelFromJson(Map<String, dynamic> json) {
  return _UserModel.fromJson(json);
}

/// @nodoc
mixin _$UserModel {
  @Id(assignable: true)
  int? get id => throw _privateConstructorUsedError;
  String get address => throw _privateConstructorUsedError;
  String get avatar => throw _privateConstructorUsedError;
  String get businessName => throw _privateConstructorUsedError;
  String get email => throw _privateConstructorUsedError;
  String get firstName => throw _privateConstructorUsedError;
  String get otherNames => throw _privateConstructorUsedError;
  String get level => throw _privateConstructorUsedError;
  String get tid => throw _privateConstructorUsedError;
  String get mid => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  String get phone => throw _privateConstructorUsedError;
  String get serial => throw _privateConstructorUsedError;
  String get terminalStatus => throw _privateConstructorUsedError;
  String get accountNumber => throw _privateConstructorUsedError;
  double get balance => throw _privateConstructorUsedError;
  String get bank => throw _privateConstructorUsedError;
  String get adminPin => throw _privateConstructorUsedError;
  Map<String, dynamic> get accessToken => throw _privateConstructorUsedError;
  bool get isLoggedIn => throw _privateConstructorUsedError;
  bool get hideBalance => throw _privateConstructorUsedError;
  List<TransactionModel> get transactions => throw _privateConstructorUsedError;
  Map<String, dynamic> get wallet => throw _privateConstructorUsedError;
  Map<String, dynamic> get summary => throw _privateConstructorUsedError;
  String get pinScreen => throw _privateConstructorUsedError;

  /// Serializes this UserModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of UserModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $UserModelCopyWith<UserModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $UserModelCopyWith<$Res> {
  factory $UserModelCopyWith(UserModel value, $Res Function(UserModel) then) =
      _$UserModelCopyWithImpl<$Res, UserModel>;
  @useResult
  $Res call(
      {@Id(assignable: true) int? id,
      String address,
      String avatar,
      String businessName,
      String email,
      String firstName,
      String otherNames,
      String level,
      String tid,
      String mid,
      String name,
      String phone,
      String serial,
      String terminalStatus,
      String accountNumber,
      double balance,
      String bank,
      String adminPin,
      Map<String, dynamic> accessToken,
      bool isLoggedIn,
      bool hideBalance,
      List<TransactionModel> transactions,
      Map<String, dynamic> wallet,
      Map<String, dynamic> summary,
      String pinScreen});
}

/// @nodoc
class _$UserModelCopyWithImpl<$Res, $Val extends UserModel>
    implements $UserModelCopyWith<$Res> {
  _$UserModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of UserModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = freezed,
    Object? address = null,
    Object? avatar = null,
    Object? businessName = null,
    Object? email = null,
    Object? firstName = null,
    Object? otherNames = null,
    Object? level = null,
    Object? tid = null,
    Object? mid = null,
    Object? name = null,
    Object? phone = null,
    Object? serial = null,
    Object? terminalStatus = null,
    Object? accountNumber = null,
    Object? balance = null,
    Object? bank = null,
    Object? adminPin = null,
    Object? accessToken = null,
    Object? isLoggedIn = null,
    Object? hideBalance = null,
    Object? transactions = null,
    Object? wallet = null,
    Object? summary = null,
    Object? pinScreen = null,
  }) {
    return _then(_value.copyWith(
      id: freezed == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as int?,
      address: null == address
          ? _value.address
          : address // ignore: cast_nullable_to_non_nullable
              as String,
      avatar: null == avatar
          ? _value.avatar
          : avatar // ignore: cast_nullable_to_non_nullable
              as String,
      businessName: null == businessName
          ? _value.businessName
          : businessName // ignore: cast_nullable_to_non_nullable
              as String,
      email: null == email
          ? _value.email
          : email // ignore: cast_nullable_to_non_nullable
              as String,
      firstName: null == firstName
          ? _value.firstName
          : firstName // ignore: cast_nullable_to_non_nullable
              as String,
      otherNames: null == otherNames
          ? _value.otherNames
          : otherNames // ignore: cast_nullable_to_non_nullable
              as String,
      level: null == level
          ? _value.level
          : level // ignore: cast_nullable_to_non_nullable
              as String,
      tid: null == tid
          ? _value.tid
          : tid // ignore: cast_nullable_to_non_nullable
              as String,
      mid: null == mid
          ? _value.mid
          : mid // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      phone: null == phone
          ? _value.phone
          : phone // ignore: cast_nullable_to_non_nullable
              as String,
      serial: null == serial
          ? _value.serial
          : serial // ignore: cast_nullable_to_non_nullable
              as String,
      terminalStatus: null == terminalStatus
          ? _value.terminalStatus
          : terminalStatus // ignore: cast_nullable_to_non_nullable
              as String,
      accountNumber: null == accountNumber
          ? _value.accountNumber
          : accountNumber // ignore: cast_nullable_to_non_nullable
              as String,
      balance: null == balance
          ? _value.balance
          : balance // ignore: cast_nullable_to_non_nullable
              as double,
      bank: null == bank
          ? _value.bank
          : bank // ignore: cast_nullable_to_non_nullable
              as String,
      adminPin: null == adminPin
          ? _value.adminPin
          : adminPin // ignore: cast_nullable_to_non_nullable
              as String,
      accessToken: null == accessToken
          ? _value.accessToken
          : accessToken // ignore: cast_nullable_to_non_nullable
              as Map<String, dynamic>,
      isLoggedIn: null == isLoggedIn
          ? _value.isLoggedIn
          : isLoggedIn // ignore: cast_nullable_to_non_nullable
              as bool,
      hideBalance: null == hideBalance
          ? _value.hideBalance
          : hideBalance // ignore: cast_nullable_to_non_nullable
              as bool,
      transactions: null == transactions
          ? _value.transactions
          : transactions // ignore: cast_nullable_to_non_nullable
              as List<TransactionModel>,
      wallet: null == wallet
          ? _value.wallet
          : wallet // ignore: cast_nullable_to_non_nullable
              as Map<String, dynamic>,
      summary: null == summary
          ? _value.summary
          : summary // ignore: cast_nullable_to_non_nullable
              as Map<String, dynamic>,
      pinScreen: null == pinScreen
          ? _value.pinScreen
          : pinScreen // ignore: cast_nullable_to_non_nullable
              as String,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$UserModelImplCopyWith<$Res>
    implements $UserModelCopyWith<$Res> {
  factory _$$UserModelImplCopyWith(
          _$UserModelImpl value, $Res Function(_$UserModelImpl) then) =
      __$$UserModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {@Id(assignable: true) int? id,
      String address,
      String avatar,
      String businessName,
      String email,
      String firstName,
      String otherNames,
      String level,
      String tid,
      String mid,
      String name,
      String phone,
      String serial,
      String terminalStatus,
      String accountNumber,
      double balance,
      String bank,
      String adminPin,
      Map<String, dynamic> accessToken,
      bool isLoggedIn,
      bool hideBalance,
      List<TransactionModel> transactions,
      Map<String, dynamic> wallet,
      Map<String, dynamic> summary,
      String pinScreen});
}

/// @nodoc
class __$$UserModelImplCopyWithImpl<$Res>
    extends _$UserModelCopyWithImpl<$Res, _$UserModelImpl>
    implements _$$UserModelImplCopyWith<$Res> {
  __$$UserModelImplCopyWithImpl(
      _$UserModelImpl _value, $Res Function(_$UserModelImpl) _then)
      : super(_value, _then);

  /// Create a copy of UserModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = freezed,
    Object? address = null,
    Object? avatar = null,
    Object? businessName = null,
    Object? email = null,
    Object? firstName = null,
    Object? otherNames = null,
    Object? level = null,
    Object? tid = null,
    Object? mid = null,
    Object? name = null,
    Object? phone = null,
    Object? serial = null,
    Object? terminalStatus = null,
    Object? accountNumber = null,
    Object? balance = null,
    Object? bank = null,
    Object? adminPin = null,
    Object? accessToken = null,
    Object? isLoggedIn = null,
    Object? hideBalance = null,
    Object? transactions = null,
    Object? wallet = null,
    Object? summary = null,
    Object? pinScreen = null,
  }) {
    return _then(_$UserModelImpl(
      id: freezed == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as int?,
      address: null == address
          ? _value.address
          : address // ignore: cast_nullable_to_non_nullable
              as String,
      avatar: null == avatar
          ? _value.avatar
          : avatar // ignore: cast_nullable_to_non_nullable
              as String,
      businessName: null == businessName
          ? _value.businessName
          : businessName // ignore: cast_nullable_to_non_nullable
              as String,
      email: null == email
          ? _value.email
          : email // ignore: cast_nullable_to_non_nullable
              as String,
      firstName: null == firstName
          ? _value.firstName
          : firstName // ignore: cast_nullable_to_non_nullable
              as String,
      otherNames: null == otherNames
          ? _value.otherNames
          : otherNames // ignore: cast_nullable_to_non_nullable
              as String,
      level: null == level
          ? _value.level
          : level // ignore: cast_nullable_to_non_nullable
              as String,
      tid: null == tid
          ? _value.tid
          : tid // ignore: cast_nullable_to_non_nullable
              as String,
      mid: null == mid
          ? _value.mid
          : mid // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      phone: null == phone
          ? _value.phone
          : phone // ignore: cast_nullable_to_non_nullable
              as String,
      serial: null == serial
          ? _value.serial
          : serial // ignore: cast_nullable_to_non_nullable
              as String,
      terminalStatus: null == terminalStatus
          ? _value.terminalStatus
          : terminalStatus // ignore: cast_nullable_to_non_nullable
              as String,
      accountNumber: null == accountNumber
          ? _value.accountNumber
          : accountNumber // ignore: cast_nullable_to_non_nullable
              as String,
      balance: null == balance
          ? _value.balance
          : balance // ignore: cast_nullable_to_non_nullable
              as double,
      bank: null == bank
          ? _value.bank
          : bank // ignore: cast_nullable_to_non_nullable
              as String,
      adminPin: null == adminPin
          ? _value.adminPin
          : adminPin // ignore: cast_nullable_to_non_nullable
              as String,
      accessToken: null == accessToken
          ? _value._accessToken
          : accessToken // ignore: cast_nullable_to_non_nullable
              as Map<String, dynamic>,
      isLoggedIn: null == isLoggedIn
          ? _value.isLoggedIn
          : isLoggedIn // ignore: cast_nullable_to_non_nullable
              as bool,
      hideBalance: null == hideBalance
          ? _value.hideBalance
          : hideBalance // ignore: cast_nullable_to_non_nullable
              as bool,
      transactions: null == transactions
          ? _value._transactions
          : transactions // ignore: cast_nullable_to_non_nullable
              as List<TransactionModel>,
      wallet: null == wallet
          ? _value._wallet
          : wallet // ignore: cast_nullable_to_non_nullable
              as Map<String, dynamic>,
      summary: null == summary
          ? _value._summary
          : summary // ignore: cast_nullable_to_non_nullable
              as Map<String, dynamic>,
      pinScreen: null == pinScreen
          ? _value.pinScreen
          : pinScreen // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

@Entity(realClass: UserModel)
@JsonSerializable(fieldRename: FieldRename.snake)
class _$UserModelImpl implements _UserModel {
  _$UserModelImpl(
      {@Id(assignable: true) this.id,
      this.address = '',
      this.avatar = '',
      this.businessName = '',
      this.email = '',
      this.firstName = '',
      this.otherNames = '',
      this.level = '',
      this.tid = '',
      this.mid = '',
      this.name = '',
      this.phone = '',
      this.serial = '',
      this.terminalStatus = '',
      this.accountNumber = '',
      this.balance = 0,
      this.bank = '',
      this.adminPin = '',
      final Map<String, dynamic> accessToken = const {},
      this.isLoggedIn = false,
      this.hideBalance = false,
      final List<TransactionModel> transactions = const [],
      final Map<String, dynamic> wallet = const {},
      final Map<String, dynamic> summary = const {},
      this.pinScreen = 'changePin'})
      : _accessToken = accessToken,
        _transactions = transactions,
        _wallet = wallet,
        _summary = summary;

  factory _$UserModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$UserModelImplFromJson(json);

  @override
  @Id(assignable: true)
  final int? id;
  @override
  @JsonKey()
  final String address;
  @override
  @JsonKey()
  final String avatar;
  @override
  @JsonKey()
  final String businessName;
  @override
  @JsonKey()
  final String email;
  @override
  @JsonKey()
  final String firstName;
  @override
  @JsonKey()
  final String otherNames;
  @override
  @JsonKey()
  final String level;
  @override
  @JsonKey()
  final String tid;
  @override
  @JsonKey()
  final String mid;
  @override
  @JsonKey()
  final String name;
  @override
  @JsonKey()
  final String phone;
  @override
  @JsonKey()
  final String serial;
  @override
  @JsonKey()
  final String terminalStatus;
  @override
  @JsonKey()
  final String accountNumber;
  @override
  @JsonKey()
  final double balance;
  @override
  @JsonKey()
  final String bank;
  @override
  @JsonKey()
  final String adminPin;
  final Map<String, dynamic> _accessToken;
  @override
  @JsonKey()
  Map<String, dynamic> get accessToken {
    if (_accessToken is EqualUnmodifiableMapView) return _accessToken;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(_accessToken);
  }

  @override
  @JsonKey()
  final bool isLoggedIn;
  @override
  @JsonKey()
  final bool hideBalance;
  final List<TransactionModel> _transactions;
  @override
  @JsonKey()
  List<TransactionModel> get transactions {
    if (_transactions is EqualUnmodifiableListView) return _transactions;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_transactions);
  }

  final Map<String, dynamic> _wallet;
  @override
  @JsonKey()
  Map<String, dynamic> get wallet {
    if (_wallet is EqualUnmodifiableMapView) return _wallet;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(_wallet);
  }

  final Map<String, dynamic> _summary;
  @override
  @JsonKey()
  Map<String, dynamic> get summary {
    if (_summary is EqualUnmodifiableMapView) return _summary;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(_summary);
  }

  @override
  @JsonKey()
  final String pinScreen;

  @override
  String toString() {
    return 'UserModel(id: $id, address: $address, avatar: $avatar, businessName: $businessName, email: $email, firstName: $firstName, otherNames: $otherNames, level: $level, tid: $tid, mid: $mid, name: $name, phone: $phone, serial: $serial, terminalStatus: $terminalStatus, accountNumber: $accountNumber, balance: $balance, bank: $bank, adminPin: $adminPin, accessToken: $accessToken, isLoggedIn: $isLoggedIn, hideBalance: $hideBalance, transactions: $transactions, wallet: $wallet, summary: $summary, pinScreen: $pinScreen)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$UserModelImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.address, address) || other.address == address) &&
            (identical(other.avatar, avatar) || other.avatar == avatar) &&
            (identical(other.businessName, businessName) ||
                other.businessName == businessName) &&
            (identical(other.email, email) || other.email == email) &&
            (identical(other.firstName, firstName) ||
                other.firstName == firstName) &&
            (identical(other.otherNames, otherNames) ||
                other.otherNames == otherNames) &&
            (identical(other.level, level) || other.level == level) &&
            (identical(other.tid, tid) || other.tid == tid) &&
            (identical(other.mid, mid) || other.mid == mid) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.phone, phone) || other.phone == phone) &&
            (identical(other.serial, serial) || other.serial == serial) &&
            (identical(other.terminalStatus, terminalStatus) ||
                other.terminalStatus == terminalStatus) &&
            (identical(other.accountNumber, accountNumber) ||
                other.accountNumber == accountNumber) &&
            (identical(other.balance, balance) || other.balance == balance) &&
            (identical(other.bank, bank) || other.bank == bank) &&
            (identical(other.adminPin, adminPin) ||
                other.adminPin == adminPin) &&
            const DeepCollectionEquality()
                .equals(other._accessToken, _accessToken) &&
            (identical(other.isLoggedIn, isLoggedIn) ||
                other.isLoggedIn == isLoggedIn) &&
            (identical(other.hideBalance, hideBalance) ||
                other.hideBalance == hideBalance) &&
            const DeepCollectionEquality()
                .equals(other._transactions, _transactions) &&
            const DeepCollectionEquality().equals(other._wallet, _wallet) &&
            const DeepCollectionEquality().equals(other._summary, _summary) &&
            (identical(other.pinScreen, pinScreen) ||
                other.pinScreen == pinScreen));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hashAll([
        runtimeType,
        id,
        address,
        avatar,
        businessName,
        email,
        firstName,
        otherNames,
        level,
        tid,
        mid,
        name,
        phone,
        serial,
        terminalStatus,
        accountNumber,
        balance,
        bank,
        adminPin,
        const DeepCollectionEquality().hash(_accessToken),
        isLoggedIn,
        hideBalance,
        const DeepCollectionEquality().hash(_transactions),
        const DeepCollectionEquality().hash(_wallet),
        const DeepCollectionEquality().hash(_summary),
        pinScreen
      ]);

  /// Create a copy of UserModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$UserModelImplCopyWith<_$UserModelImpl> get copyWith =>
      __$$UserModelImplCopyWithImpl<_$UserModelImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$UserModelImplToJson(
      this,
    );
  }
}

abstract class _UserModel implements UserModel {
  factory _UserModel(
      {@Id(assignable: true) final int? id,
      final String address,
      final String avatar,
      final String businessName,
      final String email,
      final String firstName,
      final String otherNames,
      final String level,
      final String tid,
      final String mid,
      final String name,
      final String phone,
      final String serial,
      final String terminalStatus,
      final String accountNumber,
      final double balance,
      final String bank,
      final String adminPin,
      final Map<String, dynamic> accessToken,
      final bool isLoggedIn,
      final bool hideBalance,
      final List<TransactionModel> transactions,
      final Map<String, dynamic> wallet,
      final Map<String, dynamic> summary,
      final String pinScreen}) = _$UserModelImpl;

  factory _UserModel.fromJson(Map<String, dynamic> json) =
      _$UserModelImpl.fromJson;

  @override
  @Id(assignable: true)
  int? get id;
  @override
  String get address;
  @override
  String get avatar;
  @override
  String get businessName;
  @override
  String get email;
  @override
  String get firstName;
  @override
  String get otherNames;
  @override
  String get level;
  @override
  String get tid;
  @override
  String get mid;
  @override
  String get name;
  @override
  String get phone;
  @override
  String get serial;
  @override
  String get terminalStatus;
  @override
  String get accountNumber;
  @override
  double get balance;
  @override
  String get bank;
  @override
  String get adminPin;
  @override
  Map<String, dynamic> get accessToken;
  @override
  bool get isLoggedIn;
  @override
  bool get hideBalance;
  @override
  List<TransactionModel> get transactions;
  @override
  Map<String, dynamic> get wallet;
  @override
  Map<String, dynamic> get summary;
  @override
  String get pinScreen;

  /// Create a copy of UserModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$UserModelImplCopyWith<_$UserModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
