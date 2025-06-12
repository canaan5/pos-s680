import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:go_router/go_router.dart';
import 'package:kashpay_pos/app/utils/app-dialog.dart';

part 'loading.freezed.dart';

final loadingProvider = StateNotifierProvider<LoadingProvider, LoadingModel>((ref) => LoadingProvider(LoadingModel(loading: false, message: '', isDialogOpen: false)));

@freezed
class LoadingModel with _$LoadingModel {
  factory LoadingModel({
    required bool loading,
    required String message,
    @Default(false) bool isDialogOpen,
  }) = _LoadingModel;
}

class LoadingProvider extends StateNotifier<LoadingModel> {
  LoadingProvider(LoadingModel? initialLoading) : super(initialLoading ?? LoadingModel(loading: false, message: '', isDialogOpen: false));

  void show(context, String message) {
    if (state.isDialogOpen) {
      // If dialog is already open, just update the message
      state = state.copyWith(message: message);
    } else {
      // If no dialog is open, show new dialog and update state
      state = state.copyWith(loading: true, message: message, isDialogOpen: true);
      AppDialog.showLoading(context);
    }
  }

  void hide (BuildContext context, {pop = false}) {
    if ( pop == true ) {
      context.pop();
    }

    if (state.isDialogOpen) {
      try {
        state = state.copyWith(message: '', loading: false, isDialogOpen: false);
        context.pop();
      } catch (e) {
        // If pop fails, just reset the state
        state = state.copyWith(message: '', loading: false, isDialogOpen: false);
      }
    } else {
      // Just update state if no dialog is open
      state = state.copyWith(message: '', loading: false, isDialogOpen: false);
    }
  }

  // Method to manually reset dialog state if needed
  void resetDialogState() {
    state = state.copyWith(isDialogOpen: false);
  }

  // Method to force hide with safety checks
  void forceHide(BuildContext context) {
    try {
      // Try to pop if we think dialog is open
      if (state.isDialogOpen && Navigator.canPop(context)) {
        context.pop();
      }
    } catch (e) {
      // Ignore pop errors
    } finally {
      // Always reset state
      state = state.copyWith(message: '', loading: false, isDialogOpen: false);
    }
  }
}
