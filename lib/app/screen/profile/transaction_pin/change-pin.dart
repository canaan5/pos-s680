import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kashpay_pos/app/prefs.dart';
import 'package:kashpay_pos/app/provider/app.dart';
import 'package:kashpay_pos/app/utils/app-colors.dart';
import 'package:kashpay_pos/app/utils/app-dialog.dart';
import 'package:kashpay_pos/app/utils/app.dart';
import 'package:kashpay_pos/app/widget/app-nav-bar.dart';
import 'package:kashpay_pos/app/widget/button.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:toastification/toastification.dart';


class ChangePinScreen extends ConsumerStatefulWidget {
  const ChangePinScreen({super.key});

  @override
  ChangePinState createState() => ChangePinState();
}

class ChangePinState extends ConsumerState<ChangePinScreen> {

  TextEditingController pinCtrl = TextEditingController();
  TextEditingController newPinCtrl = TextEditingController();
  TextEditingController cNewPinCtrl = TextEditingController();

  Future<void> submit() async {

    String pin = pinCtrl.text;
    String newPin = newPinCtrl.text;
    String cNewPin = cNewPinCtrl.text;
    // String message = 'Updating PIN, Please wait...';

    if ( pin.isEmpty ) {
      AppDialog.showToast(context, ToastificationType.error, 'PIN is required');

      return;
    }

    if ( newPin.isEmpty ) {
      AppDialog.showToast(context, ToastificationType.error, 'New PIN is required');

      return;
    }

    if ( cNewPin.isEmpty ) {
      AppDialog.showToast(context, ToastificationType.error, 'PIN Confirmation is required');

      return;
    }

    if ( newPin != cNewPin ) {
      AppDialog.showToast(context, ToastificationType.error, 'Mismatched PIN');

      return;
    }

    // Transaction PIN is local-only operator gating (no device API for PINs):
    // verify the current PIN against secure storage, then store the new one.
    const storage = FlutterSecureStorage();
    final io = AppUtil.getIOSOptions();
    final ao = AppUtil.getAndroidOptions();

    final currentPin = await storage.read(key: Prefs.pin, iOptions: io, aOptions: ao);
    if (currentPin != null && currentPin.isNotEmpty && currentPin != pin) {
      AppDialog.showToast(context, ToastificationType.error, 'Current PIN is incorrect');
      return;
    }

    await storage.write(key: Prefs.pin, value: newPin, iOptions: io, aOptions: ao);

    AppDialog.showToast(context, ToastificationType.success, 'PIN updated');

    if (mounted) context.pop();
  }

  @override
  void dispose() {

    // pinCtrl.dispose();
    // newPinCtrl.dispose();
    // cNewPinCtrl.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    final isDark = ref.watch(appProvider.notifier).isDark();

    AppUtil.setBarColor(colorType: isDark ? 'dark' : 'light');

    return Scaffold(
      backgroundColor: isDark ? darkColor : const Color(0xFFF2F2F2),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AppNavBar(title: 'Change PIN'),
            Expanded(
              child: ListView(
                padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 1.h),
                children: [
                  Gap(3.h),
                  _label('Current PIN', isDark),
                  const Gap(10),
                  _pinField(pinCtrl, isDark),

                  Gap(3.h),

                  _label('New PIN', isDark),
                  const Gap(10),
                  _pinField(newPinCtrl, isDark),

                  Gap(3.h),

                  _label('Confirm New PIN', isDark),
                  const Gap(10),
                  _pinField(cNewPinCtrl, isDark),

                  Gap(5.h),

                  Align(
                    alignment: Alignment.center,
                    child: Button(
                      onPressed: () => submit(),
                      text: 'Change PIN',
                      colour: primaryColour,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _label(String text, bool isDark) {
    return Text(
      text,
      textAlign: TextAlign.center,
      style: GoogleFonts.inter(
        fontSize: 15,
        fontWeight: FontWeight.w500,
        color: isDark ? darkColor[3] : darkColor[7],
      ),
    );
  }

  Widget _pinField(TextEditingController controller, bool isDark) {
    return PinCodeTextField(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      keyboardType: TextInputType.number,
      length: 4,
      obscureText: true,
      animationType: AnimationType.fade,
      pinTheme: PinTheme(
        shape: PinCodeFieldShape.box,
        borderRadius: BorderRadius.circular(12),
        fieldHeight: 13.w,
        fieldWidth: 12.w,
        borderWidth: 1,
        activeColor: primaryColour,
        inactiveColor: isDark ? darkColor[7] : darkColor[2],
        selectedColor: primaryColour,
        activeFillColor: isDark ? darkColor[9]! : Colors.white,
        selectedFillColor: primaryColour[1]!,
        inactiveFillColor: isDark ? darkColor[9]! : Colors.white,
      ),
      enableActiveFill: true,
      cursorColor: isDark ? Colors.white : darkColor,
      backgroundColor: Colors.transparent,
      animationDuration: const Duration(milliseconds: 300),
      controller: controller,
      appContext: context,
    );
  }
}
