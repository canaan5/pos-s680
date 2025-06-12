import 'package:freezed_annotation/freezed_annotation.dart';

part 'fee.freezed.dart';
part 'fee.g.dart';

@freezed
class FeeModel with _$FeeModel {

  @JsonSerializable(fieldRename: FieldRename.snake)
  factory FeeModel({
    @Default('') String service,
    @Default(0) double amount,
    @Default('') String amountType,
    @Default(0) double cap,
    @Default(0) double minAmount,
    @Default(0) double maxAmount,
  }) = _FeeModel;

  static const fromJsonFactory = _$FeeModelFromJson;

  factory FeeModel.fromJson(Map<String, dynamic> json) =>
      _$FeeModelFromJson(json);
}
