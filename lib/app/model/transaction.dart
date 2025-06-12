import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:kashpay_pos/app/model/service.dart';

part 'transaction.freezed.dart';
part 'transaction.g.dart';

@freezed
class TransactionModel with _$TransactionModel {

  @JsonSerializable(fieldRename: FieldRename.snake)
  factory TransactionModel({
    required ServiceModel service,
    @Default('') String provider,
    @Default(0) double amount,
    @Default(0) double charge,
    @Default(0) double totalAmount,
    @Default('') String reference,
    @Default('') String stan,
    @Default('') String status,
    @Default('') String info,
    @Default('') String recipient,
    @Default('') String bankName,
    @Default('') String accountName,
    @Default('') String address,
    @Default('') String powerToken,
    @Default({}) Map<String, dynamic> meta,
    @Default('') String createdAt,
    @Default('') String responseCode,
    @Default('') String responseMsg,
  }) = _TransactionModel;

  static const fromJsonFactory = _$TransactionModelFromJson;

  factory TransactionModel.fromJson(Map<String, dynamic> json) => _$TransactionModelFromJson(json);
}
