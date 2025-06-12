import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:toastification/toastification.dart';

import '../../../contract/i_user_facade.dart';
import '../../../di/service_locator.dart';
import '../../../prefs.dart';
import '../../../provider/app.dart';
import '../../../provider/loading.dart';
import '../../../provider/signup.dart';
import '../../../provider/user.dart';
import '../../../utils/app-colors.dart';
import '../../../utils/app-dialog.dart';
import '../../../utils/app.dart';
import '../../../utils/asset.dart';
import '../../../widget/button.dart';
import '../../../widget/header.dart';


class ResetPinScreen extends ConsumerStatefulWidget {
  const ResetPinScreen({super.key});

  @override
  ResetPinState createState() => ResetPinState();
}

class ResetPinState extends ConsumerState<ResetPinScreen> {
  FlutterSecureStorage storage = const FlutterSecureStorage();

  TextEditingController otpCtrl = TextEditingController();
  TextEditingController phoneCtrl = TextEditingController();
  TextEditingController pinCtrl = TextEditingController();
  TextEditingController cPinCtrl = TextEditingController();
  bool otpSent = false;

  Future<void> sendOtp() async {
    String phone = phoneCtrl.text;

    if ( phone.isEmpty ) {
      AppDialog.showToast(context, ToastificationType.error, 'Phone number is required');

      return;
    }

    ref.read(loadingProvider.notifier).show(context, "Please wait...");

    await getIt<IUserFacade>().requestOtp(phone: phone).then((response) {response
        .fold(
            (failure) {

          ref.read(loadingProvider.notifier).hide(context);

          failure.map(
              serverError: (e) {
                AppDialog.showToast(context, ToastificationType.error, e.message);
              },
              apiFailure: (e) {
                AppDialog.showToast(context, ToastificationType.error, e.message);
              }
          );
        }, (success) {
      ref.read(loadingProvider.notifier).hide(context);

      if ( success['success'] == true ) {
        AppDialog.showToast(context, ToastificationType.success, success['message']);

        setState(() {
          otpSent = true;
        });
      }
      else {
        AppDialog.showToast(context, ToastificationType.error, success['message']);
      }
    });
    });
  }

  Future<void> submit() async {

    String? deviceId = await AppUtil.deviceId();
    String phone = phoneCtrl.text;
    String otp = otpCtrl.text;

    if ( otp.isEmpty ) {
      AppDialog.showToast(context, ToastificationType.error, 'OTP is required');

      return;
    }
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

    ref.read(loadingProvider.notifier).show(context, "Resetting your PIN, Please wait...");

    Map<String, dynamic> payload = {
      'otp': otp,
      'pin': pin,
      'confirm_pin': confirmPin
    };
    await getIt<IUserFacade>().resetPin(payload: payload).then((response) {response
        .fold(
            (failure) {

          ref.read(loadingProvider.notifier).hide(context);

          failure.map(
              serverError: (e) {
                AppDialog.showToast(context, ToastificationType.error, e.message);
              },
              apiFailure: (e) {
                otpCtrl.clear();
                AppDialog.showToast(context, ToastificationType.error, e.message!);
              }
          );
        },
            (res) async {
          if ( res['success'] == true ) {
            ref.read(loadingProvider.notifier).hide(context);

            AppDialog.showToast(context, ToastificationType.success, res['message']);

            FlutterSecureStorage storage = const FlutterSecureStorage();
            await storage.write(
              key: Prefs.pin,
              value: pin,
              iOptions: AppUtil.getIOSOptions(),
              aOptions: AppUtil.getAndroidOptions(),
            );

            context.go('/');
          }
          else {
            AppDialog.showToast(context, ToastificationType.error, res['message']);
          }
        }
    );
    });
  }

  @override
  Widget build(BuildContext context) {

    final app = ref.watch(appProvider.notifier);

    if ( app.isLight() ) {
      AppUtil.setBarColor(colorType: 'light', colorCode: Colors.white);
    }
    else {
      AppUtil.setBarColor(colorType: 'dark');
    }

    return Scaffold(
      body: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              Gap(2.h),

              GestureDetector(
                  onTap: () => context.pop(),
                  child: SvgPicture.asset(Asset.arrowLeft, color: app.isDark() ? bgColour : darkColor)
              ),

              Gap(1.5.h),


              Gap(2.h),

              const MyHeader(
                  title: 'Reset PIN',
                  subTitle: 'Please provide your registered phone number'
              ),

              Expanded(
                child: ListView(
                  children: [

                    if ( !otpSent )
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [

                          Gap(3.h),

                          Text("Phone Number", style: GoogleFonts.manrope(
                              color: darkColor[3], fontWeight: FontWeight.bold
                          )),
                          const Gap(5),
                          TextFormField(
                            controller: phoneCtrl,
                            textInputAction: TextInputAction.done,
                            keyboardType: TextInputType.number,
                            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                            autofocus: true,
                            decoration: InputDecoration(
                                hintText: 'Phone number',
                                prefixIcon: Icon(Icons.call_outlined, color: darkColor[4])
                            ),
                            onChanged: (String value) => ref.read(signupProvider.notifier).onPhone(value.trim()),
                          ),

                          Gap(3.h),

                          Align(
                            alignment: Alignment.center,
                            child: Button(
                              onPressed: () => sendOtp(),
                              text: "Proceed",
                            ),
                          ),
                        ],
                      ),



                    if ( otpSent )
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [

                          Gap(3.h),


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
                            cursorColor: app.isLight() ? Colors.black : secondaryColour,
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
                            cursorColor: app.isLight() ? Colors.black : secondaryColour,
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
                            cursorColor: app.isLight() ? Colors.black : secondaryColour,
                            animationDuration: const Duration(milliseconds: 300),
                            controller: cPinCtrl,
                            appContext: context,
                          ),



                          Gap(3.h),

                          Align(
                            alignment: Alignment.center,
                            child: Button(
                                onPressed: () => submit(),
                                text: "Reset PIN",
                                colour: yellowColour,
                                darkColor: darkColor
                            ),
                          ),

                          Gap(2.h),
                        ],
                      ),


                    Gap(2.h),
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

}
