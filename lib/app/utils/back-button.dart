import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kashpay_pos/app/utils/app-colors.dart';
import 'package:kashpay_pos/app/utils/app.dart';
import 'package:kashpay_pos/app/widget/button.dart';

/// Root back-button dispatcher that guarantees the Android hardware back button
/// can never silently exit the POS app.
///
/// Normal in-app navigation is untouched: [didPopRoute] first lets go_router try
/// to pop the current route. Only when there is nothing left to pop — the case
/// where the OS would otherwise terminate the app — do we intercept and show an
/// exit-confirmation modal instead. The app exits only if the operator confirms.
class ConfirmExitBackButtonDispatcher extends RootBackButtonDispatcher {
  bool _confirming = false;

  @override
  Future<bool> didPopRoute() async {
    // Let the app (go_router) handle the back press first.
    final handled = await super.didPopRoute();
    if (handled) return true;

    // go_router had nothing to pop, so a normal back press would exit the app.
    // Intercept it and ask the operator to confirm instead.
    if (_confirming) return true;

    _confirming = true;
    final shouldExit = await _showExitConfirmation();
    _confirming = false;

    // Returning false lets the framework perform the real system pop (exit);
    // true marks the press as handled so the app stays open.
    return !shouldExit;
  }

  Future<bool> _showExitConfirmation() async {
    final context = AppUtil.navigatorKey.currentContext;
    if (context == null) return false;

    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (context) => const _ExitConfirmationDialog(),
    );

    return confirmed ?? false;
  }
}

class _ExitConfirmationDialog extends StatelessWidget {
  const _ExitConfirmationDialog();

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 32),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Exit app?',
              style: TextStyle(
                fontFamily: 'ClashDisplay',
                fontSize: 20,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.4,
                color: Color(0xFF010101),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Are you sure you want to close the app?',
              textAlign: TextAlign.center,
              style: GoogleFonts.manrope(
                fontSize: 14,
                color: darkColor[5],
              ),
            ),
            const SizedBox(height: 24),
            Button(
              text: 'Stay',
              block: true,
              onPressed: () => Navigator.of(context).pop(false),
            ),
            const SizedBox(height: 12),
            Button(
              text: 'Exit',
              outline: true,
              block: true,
              // Confirming returns true; the dispatcher then performs the real
              // system pop that closes the app.
              onPressed: () => Navigator.of(context).pop(true),
            ),
          ],
        ),
      ),
    );
  }
}
