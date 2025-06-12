import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kashpay_pos/app/contract/i_user_facade.dart';
import 'package:kashpay_pos/app/di/service_locator.dart';
import 'package:kashpay_pos/app/provider/app.dart';
import 'package:kashpay_pos/app/provider/loading.dart';
import 'package:kashpay_pos/app/provider/signup.dart';
import 'package:kashpay_pos/app/provider/user.dart';
import 'package:kashpay_pos/app/utils/app-colors.dart';
import 'package:kashpay_pos/app/utils/app-dialog.dart';
import 'package:kashpay_pos/app/utils/app.dart';
import 'package:kashpay_pos/app/utils/asset.dart';
import 'package:kashpay_pos/app/widget/button.dart';
import 'package:kashpay_pos/app/widget/header.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:toastification/toastification.dart';


class ResetPasswordScreen extends ConsumerStatefulWidget {
  const ResetPasswordScreen({Key? key}) : super(key: key);

  @override
  ResetPasswordState createState() => ResetPasswordState();
}

class ResetPasswordState extends ConsumerState<ResetPasswordScreen> {

  FlutterSecureStorage storage = const FlutterSecureStorage();

  TextEditingController otpCtrl = TextEditingController();
  TextEditingController phoneCtrl = TextEditingController();
  TextEditingController passwordCtrl = TextEditingController();
  bool otpSent = false;
  bool hidePassword = true;

  @override
  void initState() {
    super.initState();

    storage.deleteAll();
  }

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
    String password = passwordCtrl.text;

    if ( otp.isEmpty ) {
      AppDialog.showToast(context, ToastificationType.error, 'OTP is required');

      return;
    }

    if ( password.isEmpty ) {
      AppDialog.showToast(context, ToastificationType.error, 'Password is required');

      return;
    }

    ref.read(loadingProvider.notifier).show(context, "Resetting your password, Please wait...");

    Map<String, dynamic> payload = {
      'phone': phone,
      'otp': otp,
      'password': password,
      'deviceId': deviceId
    };
    await getIt<IUserFacade>().resetAccount(payload: payload).then((response) {response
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

            ref.read(userProvider.notifier).logout();

            context.go('/login');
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
                title: 'Reset Password',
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

                          Text("OTP", style: GoogleFonts.manrope(
                              color: darkColor[3], fontWeight: FontWeight.bold
                          )),
                          const Gap(5),
                          TextFormField(
                            controller: otpCtrl,
                            textInputAction: TextInputAction.next,
                            keyboardType: TextInputType.number,
                            maxLength: 6,
                            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                            decoration: InputDecoration(
                                hintText: 'OTP',
                                counterText: '',
                                suffixIcon: Icon(Icons.pin, color: darkColor[4]),
                            ),
                          ),

                          Gap(3.h),

                          Text("Password", style: GoogleFonts.manrope(
                              color: darkColor[3], fontWeight: FontWeight.bold
                          )),
                          const Gap(5),
                          TextFormField(
                            controller: passwordCtrl,
                            textInputAction: TextInputAction.done,
                            keyboardType: TextInputType.text,
                            obscureText: hidePassword,
                            decoration: InputDecoration(
                                hintText: 'Password: minimum of 6 characters',
                                prefixIcon: Icon(Icons.password_outlined, color: darkColor[4]),
                                suffixIcon: GestureDetector(
                                    onTap: () => setState(() => hidePassword = !hidePassword),
                                    child: Icon(Icons.remove_red_eye_sharp, color: darkColor[2])
                                )
                            )
                          ),

                          Gap(3.h),

                          Align(
                            alignment: Alignment.center,
                            child: Button(
                              onPressed: () => submit(),
                              text: "Reset Password",
                            ),
                          ),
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
