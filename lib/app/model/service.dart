import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:kashpay_pos/app/model/fee.dart';

part 'service.freezed.dart';
part 'service.g.dart';

@freezed
class ServiceModel with _$ServiceModel {

  factory ServiceModel({
    @Default(0) int id,
    @Default('') String slug,
    @Default('') String name,
  }) = _ServiceModel;

  static const fromJsonFactory = _$ServiceModelFromJson;

  factory ServiceModel.fromJson(Map<String, dynamic> json) => _$ServiceModelFromJson(json);

  factory ServiceModel.empty() => ServiceModel();
}
