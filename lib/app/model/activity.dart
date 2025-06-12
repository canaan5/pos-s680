import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:kashpay_pos/app/model/wallet-transaction.dart';
import 'package:objectbox/objectbox.dart';

part 'activity.freezed.dart';
part 'activity.g.dart';

@freezed
class ActivityModel with _$ActivityModel {

  @Entity(realClass: ActivityModel)

  factory ActivityModel({
    @Id(assignable: true) int? id,
    @Default(true) bool loading,
    @Default(0) double balance,
    @Default(0) double credit,
    @Default(0) double debit,
    @Default({}) Map<String, dynamic> chart,
    @Default([]) List<WalletTransactionModel> transactions,
    @Default('This Month') String filter,
  }) = _ActivityModel;

  static const fromJsonFactory = _$ActivityModelFromJson;

  factory ActivityModel.fromJson(Map<String, dynamic> json) => _$ActivityModelFromJson(json);
}
