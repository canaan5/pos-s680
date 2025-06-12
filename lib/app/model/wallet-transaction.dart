import 'package:freezed_annotation/freezed_annotation.dart';

part 'wallet-transaction.freezed.dart';
part 'wallet-transaction.g.dart';

@freezed
class WalletTransactionModel with _$WalletTransactionModel {

  @JsonSerializable(fieldRename: FieldRename.snake)
  factory WalletTransactionModel({
    @Default('') String service,
    @Default('') String reference,
    @Default(0) double amount,
    @Default(0) double prevBalance,
    @Default(0) double newBalance,
    @Default('') String status,
    @Default('') String action,
    @Default('') String type,
    @Default('') String info,
    @Default('') String createdAt,
  }) = _WalletTransactionModel;

  static const fromJsonFactory = _$WalletTransactionModelFromJson;

  factory WalletTransactionModel.fromJson(Map<String, dynamic> json) => _$WalletTransactionModelFromJson(json);
}
