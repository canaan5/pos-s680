import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kashpay_pos/app/provider/user.dart';
import 'package:kashpay_pos/app/utils/app-colors.dart';
import 'package:kashpay_pos/app/utils/app-dialog.dart';
import 'package:kashpay_pos/app/utils/app.dart';
import 'package:kashpay_pos/app/utils/asset.dart';
import 'package:kashpay_pos/app/widget/button.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:toastification/toastification.dart';


class ChangeAdminPin extends ConsumerStatefulWidget {
  const ChangeAdminPin({super.key});

  @override
  ChangeAdminPinState createState() => ChangeAdminPinState();
}

class ChangeAdminPinState extends ConsumerState<ChangeAdminPin> {

  TextEditingController pinCtrl = TextEditingController();
  TextEditingController newPinCtrl = TextEditingController();
  TextEditingController cNewPinCtrl = TextEditingController();
  FlutterSecureStorage storage = const FlutterSecureStorage();


  Future<void> submit() async {

    String pin = pinCtrl.text;
    String newPin = newPinCtrl.text;
    String cNewPin = cNewPinCtrl.text;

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

    // Verify the current admin PIN locally, then persist the new one. PIN
    // gating is local on the device — there is no device API for PINs.
    final currentAdminPin = ref.read(userProvider).adminPin;
    if (currentAdminPin.isNotEmpty && currentAdminPin != '0000' && pin != currentAdminPin) {
      AppDialog.showToast(context, ToastificationType.error, 'Current Admin PIN is incorrect');
      return;
    }

    ref.read(userProvider.notifier).persistAdminPin(newPin);

    AppDialog.showToast(context, ToastificationType.success, 'Admin PIN updated');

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

    AppUtil.setBarColor(colorCode: bgColour);

    return Scaffold(
      backgroundColor: bgColour,
      body: SafeArea(
        child: Container(
          width: 100.w,
          height: 100.h,
          padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              Gap(2.h),

              Row(
                children: [
                  Expanded(
                      child: Text('Change Admin PIN', style: GoogleFonts.manrope(
                          color: darkColor, fontWeight: FontWeight.bold, fontSize: 20.sp
                      ))
                  ),

                  GestureDetector(
                      onTap: () => context.pop(),
                      child: SvgPicture.asset(Asset.closeLight, color: secondaryColour)
                  )
                ],
              ),

              Gap(3.h),

              Expanded(
                  child: ListView(
                    children: [
                      Gap(5.h),

                      Text("PIN", style: GoogleFonts.manrope(
                          fontSize: 18.sp, color: darkColor[4]
                      )),
                      const Divider(),
                      PinCodeTextField(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly
                          ],
                          keyboardType: TextInputType.number,
                          length: 4,
                          obscureText: true,
                          animationType: AnimationType.fade,
                          pinTheme: PinTheme(
                              shape: PinCodeFieldShape.underline,
                              borderRadius: BorderRadius.circular(12),
                              fieldHeight: 13.w,
                              fieldWidth: 12.w,
                              borderWidth: 1,
                              activeColor: primaryColour,
                              inactiveColor: secondaryColour,
                              selectedColor: secondaryColour,
                              selectedFillColor: primaryColour[2],
                              disabledColor: secondaryColour,
                              inactiveFillColor: secondaryColour[1]
                          ),
                          cursorColor: Colors.black,
                          animationDuration: const Duration(milliseconds: 300),
                          controller: pinCtrl,
                          appContext: context,
                        ),

                      Gap(2.h),

                      Text("New PIN", style: GoogleFonts.manrope(
                          fontSize: 18.sp, color: darkColor[4]
                      )),
                      const Divider(),
                      PinCodeTextField(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly
                        ],
                        keyboardType: TextInputType.number,
                        length: 4,
                        obscureText: true,
                        animationType: AnimationType.fade,
                        pinTheme: PinTheme(
                            shape: PinCodeFieldShape.underline,
                            borderRadius: BorderRadius.circular(12),
                            fieldHeight: 13.w,
                            fieldWidth: 12.w,
                            borderWidth: 1,
                            activeColor: primaryColour,
                            inactiveColor: secondaryColour,
                            selectedColor: secondaryColour,
                            selectedFillColor: primaryColour[2],
                            disabledColor: secondaryColour,
                            inactiveFillColor: secondaryColour[1]
                        ),
                        cursorColor: Colors.black,
                        animationDuration: const Duration(milliseconds: 300),
                        controller: newPinCtrl,
                        appContext: context,
                      ),

                      Gap(2.h),

                      Text("Confirm New PIN", style: GoogleFonts.manrope(
                          fontSize: 18.sp, color: darkColor[4]
                      )),
                      const Divider(),
                      PinCodeTextField(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly
                        ],
                        keyboardType: TextInputType.number,
                        length: 4,
                        obscureText: true,
                        animationType: AnimationType.fade,
                        pinTheme: PinTheme(
                            shape: PinCodeFieldShape.underline,
                            borderRadius: BorderRadius.circular(12),
                            fieldHeight: 13.w,
                            fieldWidth: 12.w,
                            borderWidth: 1,
                            activeColor: primaryColour,
                            inactiveColor: secondaryColour,
                            selectedColor: secondaryColour,
                            selectedFillColor: primaryColour[2],
                            disabledColor: secondaryColour,
                            inactiveFillColor: secondaryColour[1]
                        ),
                        cursorColor: Colors.black,
                        animationDuration: const Duration(milliseconds: 300),
                        controller: cNewPinCtrl,
                        appContext: context,
                      ),



                      Gap(5.h),

                      Align(
                        alignment: Alignment.center,
                        child: Button(
                          onPressed: () => submit(),
                          text: 'Change Admin PIN',
                          colour: primaryColour,
                          // darkColor: darkColor
                        ),
                      ),
                    ],
                  )
              ),
            ],
          ),
        ),
      ),
    );
  }

}
