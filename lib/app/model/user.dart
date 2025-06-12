import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:objectbox/objectbox.dart';
import 'package:kashpay_pos/app/model/transaction.dart';

part 'user.freezed.dart';
part 'user.g.dart';

@freezed
class UserModel with _$UserModel {

  @Entity(realClass: UserModel)

  @JsonSerializable(fieldRename: FieldRename.snake)
  factory UserModel({
    @Id(assignable: true) int? id,
    @Default('') String address,
    @Default('') String avatar,
    @Default('') String businessName,
    @Default('') String email,
    @Default('') String firstName,
    @Default('') String otherNames,
    @Default('') String level,
    @Default('') String tid,
    @Default('') String mid,
    @Default('') String name,
    @Default('') String phone,
    @Default('') String serial,
    @Default('') String terminalStatus,
    @Default('') String accountNumber,
    @Default(0) double balance,
    @Default('') String bank,
    @Default('') String adminPin,
    @Default({}) Map<String, dynamic> accessToken,
    @Default(false) bool isLoggedIn,
    @Default(false) bool hideBalance,
    @Default([]) List<TransactionModel> transactions,
    @Default({}) Map<String, dynamic> wallet,
    @Default({}) Map<String, dynamic> summary,
    @Default('changePin') String pinScreen,
  }) = _UserModel;

  static const fromJsonFactory = _$UserModelFromJson;

  factory UserModel.fromJson(Map<String, dynamic> json) =>
      _$UserModelFromJson(json);
}
