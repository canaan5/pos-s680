import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'app-model.freezed.dart';

@freezed
class AppModel with _$AppModel {
  factory AppModel({
    @Default(ThemeMode.light) ThemeMode theme,
  }) = _AppModel;
}