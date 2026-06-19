import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:go_router/go_router.dart';
import 'package:kashpay_pos/app/utils/app-dialog.dart';

part 'loading.freezed.dart';

/// Default countdown shown alongside the processing message while a card
/// transaction goes online. Matches the native PIN/online timeout window.
const int kProcessingCountdownSeconds = 60;

final loadingProvider = StateNotifierProvider<LoadingProvider, LoadingModel>((ref) => LoadingProvider(LoadingModel(loading: false, message: '', isDialogOpen: false)));

@freezed
class LoadingModel with _$LoadingModel {
  factory LoadingModel({
    required bool loading,
    required String message,
    @Default(false) bool isDialogOpen,
    @Default(false) bool countdownActive,
    @Default(0) int secondsRemaining,
  }) = _LoadingModel;
}

class LoadingProvider extends StateNotifier<LoadingModel> {
  LoadingProvider(LoadingModel? initialLoading) : super(initialLoading ?? LoadingModel(loading: false, message: '', isDialogOpen: false));

  Timer? _countdownTimer;

  /// Start a visible count-down (seconds) alongside the processing message.
  /// Holds at 0 when it runs out rather than going negative; the dialog swaps
  /// to a "still processing" hint. Always cancelled by [hide]/[forceHide].
  void startCountdown([int seconds = kProcessingCountdownSeconds]) {
    _countdownTimer?.cancel();
    state = state.copyWith(countdownActive: true, secondsRemaining: seconds);
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final next = state.secondsRemaining - 1;
      if (next <= 0) {
        state = state.copyWith(secondsRemaining: 0);
        timer.cancel();
      } else {
        state = state.copyWith(secondsRemaining: next);
      }
    });
  }

  void _stopCountdown() {
    _countdownTimer?.cancel();
    _countdownTimer = null;
  }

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
    _stopCountdown();
    if ( pop == true ) {
      context.pop();
    }

    if (state.isDialogOpen) {
      try {
        state = state.copyWith(message: '', loading: false, isDialogOpen: false, countdownActive: false, secondsRemaining: 0);
        context.pop();
      } catch (e) {
        // If pop fails, just reset the state
        state = state.copyWith(message: '', loading: false, isDialogOpen: false, countdownActive: false, secondsRemaining: 0);
      }
    } else {
      // Just update state if no dialog is open
      state = state.copyWith(message: '', loading: false, isDialogOpen: false, countdownActive: false, secondsRemaining: 0);
    }
  }

  // Method to manually reset dialog state if needed
  void resetDialogState() {
    state = state.copyWith(isDialogOpen: false);
  }

  // Method to force hide with safety checks
  void forceHide(BuildContext context) {
    _stopCountdown();
    try {
      // Try to pop if we think dialog is open
      if (state.isDialogOpen && Navigator.canPop(context)) {
        context.pop();
      }
    } catch (e) {
      // Ignore pop errors
    } finally {
      // Always reset state
      state = state.copyWith(message: '', loading: false, isDialogOpen: false, countdownActive: false, secondsRemaining: 0);
    }
  }

  @override
  void dispose() {
    _stopCountdown();
    super.dispose();
  }
}
