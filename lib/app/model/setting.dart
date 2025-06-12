import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:objectbox/objectbox.dart';

part 'setting.freezed.dart';

@freezed
class Setting with _$Setting {

  @Entity(realClass: Setting)

  factory Setting({
    @Id(assignable: true) int? id,
    @Default(false) bool auth,
  }) = _Setting;
}