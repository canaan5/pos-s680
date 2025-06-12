import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_custom_clippers/flutter_custom_clippers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kashpay_pos/app/contract/i_user_facade.dart';
import 'package:kashpay_pos/app/di/service_locator.dart';
import 'package:kashpay_pos/app/prefs.dart';
import 'package:kashpay_pos/app/provider/loading.dart';
import 'package:kashpay_pos/app/provider/signup.dart';
import 'package:kashpay_pos/app/utils/app-colors.dart';
import 'package:kashpay_pos/app/utils/app-dialog.dart';
import 'package:kashpay_pos/app/utils/app.dart';
import 'package:kashpay_pos/app/widget/button.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:toastification/toastification.dart';


class PinSetupScreen extends ConsumerStatefulWidget {
  const PinSetupScreen({Key? key}) : super(key: key);

  @override
  PinSetupState createState() => PinSetupState();
}

class PinSetupState extends ConsumerState<PinSetupScreen> {

  FlutterSecureStorage storage = const FlutterSecureStorage();

  TextEditingController otpCtrl = TextEditingController();
  TextEditingController pinCtrl = TextEditingController();
  TextEditingController cPinCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
  }

  Future<void> submit() async {

    String otp = otpCtrl.text;
    String pin = pinCtrl.text;
    String confirmPin = cPinCtrl.text;

    if ( otp.isEmpty ) {
      AppDialog.showToast(context, ToastificationType.error, 'OTP is required');

      return;
    }

    if ( pin.isEmpty ) {
      AppDialog.showToast(context, ToastificationType.error, 'PIN is required');

      return;
    }

    if ( confirmPin.isEmpty ) {
      AppDialog.showToast(context, ToastificationType.error, 'Confirm PIN is required');

      return;
    }

    if ( pin != confirmPin ) {
      AppDialog.showToast(context, ToastificationType.error, 'Mismatched PIN');

      return;
    }

    ref.read(loadingProvider.notifier).show(context, "We are setting up your account, this will only take a few seconds");

    Map<String, dynamic> payload = {
      'otp': otp,
      'pin': pin,
      'phone': ref.read(signupProvider).phone,
    };
    await getIt<IUserFacade>().verify(payload: payload).then((response) {response
        .fold(
            (failure) {

              ref.read(loadingProvider.notifier).hide(context);

          failure.map(
              serverError: (e) {
                AppDialog.showToast(context, ToastificationType.error, e.message);
              },
              apiFailure: (e) {
                AppDialog.showToast(context, ToastificationType.error, e.message!);
              }
          );
        },
            (success) async {
              ref.read(loadingProvider.notifier).hide(context);

              await storage.deleteAll(
                iOptions: AppUtil.getIOSOptions(),
                aOptions: AppUtil.getAndroidOptions(),
              );

              await storage.write(
                key: Prefs.phone,
                value: ref.read(signupProvider).phone,
                iOptions: AppUtil.getIOSOptions(),
                aOptions: AppUtil.getAndroidOptions(),
              );

              await storage.write(
                key: Prefs.pin,
                value: pin,
                iOptions: AppUtil.getIOSOptions(),
                aOptions: AppUtil.getAndroidOptions(),
              );

              await storage.write(
                key: Prefs.password,
                value: ref.read(signupProvider).password,
                iOptions: AppUtil.getIOSOptions(),
                aOptions: AppUtil.getAndroidOptions(),
              );

              context.go('/login');
            }
    );
    });
  }

  @override
  Widget build(BuildContext context) {

    AppUtil.setBarColor(colorCode: primaryColour, type: 'top');

    return Scaffold(
      backgroundColor: bgColour,
      body: SafeArea(
        child: Column(
          children: [
            ClipPath(
              clipper: WaveClipperOne(flip: true),
              child: Container(
                height: 30.h,
                width: 100.w,
                color: primaryColour,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Gap(3.h),

                    Text("OTP & PIN", style: GoogleFonts.manrope(
                        fontSize: 30.sp, color: yellowColour, fontWeight: FontWeight.w700
                    )),

                    Gap(2.h),

                    Text("Account verification & PIN setup", style: GoogleFonts.manrope(
                        fontSize: 22.sp, color: Colors.white, fontWeight: FontWeight.w500
                    )),
                  ],
                ),
              ),
            ),

            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: ListView(
                  children: [

                    Gap(2.h),

                    Text("Please enter the activation code we sent to ${ref.read(signupProvider).email}", style: GoogleFonts.manrope(
                      fontSize: 14.sp, color: darkColor[4]
                    )),

                    Gap(1.h),

                    PinCodeTextField(
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly
                      ],
                      keyboardType: TextInputType.number,
                      length: 6,
                      obscureText: false,
                      autoFocus: true,
                      animationType: AnimationType.fade,
                      pinTheme: PinTheme(
                          shape: PinCodeFieldShape.underline,
                          borderRadius: BorderRadius.circular(12),
                          fieldHeight: 13.w,
                          fieldWidth: 12.w,
                          activeFillColor: primaryColour[2],
                          borderWidth: 1,
                          activeColor: primaryColour,
                          inactiveColor: yellowColour,
                          selectedColor: yellowColour,
                          selectedFillColor: primaryColour[2],
                          disabledColor: secondaryColour,
                          inactiveFillColor: yellowColour[2]
                      ),
                      cursorColor: Colors.black,
                      animationDuration: const Duration(milliseconds: 300),
                      controller: otpCtrl,
                      appContext: context,
                    ),


                    Gap(4.h),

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

                    Text("Confirm PIN", style: GoogleFonts.manrope(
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
                      controller: cPinCtrl,
                      appContext: context,
                    ),



                    Gap(3.h),

                    Align(
                      alignment: Alignment.center,
                      child: Button(
                        onPressed: () => submit(),
                        text: "Take me in",
                        colour: yellowColour,
                        darkColor: darkColor
                      ),
                    ),

                    Gap(2.h),
                  ],
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}
