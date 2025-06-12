import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:kashpay_pos/app/model/app-model.dart';
import 'package:kashpay_pos/app/prefs.dart';

part 'app.freezed.dart';

final appProvider = StateNotifierProvider<AppProvider, AppModel>((ref) => AppProvider(AppModel(theme: ThemeMode.light)));

@freezed
class LoadingModel with _$LoadingModel {
  factory LoadingModel({
    required bool loading,
    required String message,
  }) = _LoadingModel;
}

class AppProvider extends StateNotifier<AppModel> {
  AppProvider(AppModel? initialLoading) : super(initialLoading ?? AppModel());

  void setTheme(String theme) {
    state = state.copyWith(theme: getTheme(theme));
    Prefs.setString(Prefs.theme, theme);
  }

  ThemeMode getTheme(String themeString) {
    ThemeMode theme = ThemeMode.light;

    switch( themeString ) {
      case 'DARK':
        theme = ThemeMode.dark;
        break;
      case 'DEFAULT':
        theme = ThemeMode.system;
        break;
      default:
        break;
    }

    return theme;
  }


  bool isDark() {
    return state.theme == ThemeMode.dark;
  }

  bool isLight() {
    return state.theme == ThemeMode.light;
  }
}
