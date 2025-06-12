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


class VerifyAccountScreen extends ConsumerStatefulWidget {
  const VerifyAccountScreen({super.key});

  @override
  VerifyAccountScreenState createState() => VerifyAccountScreenState();
}

class VerifyAccountScreenState extends ConsumerState<VerifyAccountScreen> {

  FlutterSecureStorage storage = const FlutterSecureStorage();

  TextEditingController otpCtrl = TextEditingController();


  Future<void> submit() async {

    String otp = otpCtrl.text;

    if ( otp.isEmpty ) {
      AppDialog.showToast(context, ToastificationType.error, 'OTP is required');

      return;
    }

    ref.read(loadingProvider.notifier).show(context, "Resetting your password, Please wait...");

    Map<String, dynamic> payload = {'otp': otp, 'phone': ref.watch(signupProvider).phone};
    await getIt<IUserFacade>().verify(payload: payload).then((response) {response
        .fold((failure) {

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
        }, (res) async {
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

    if ( app.isDark() ) {
      AppUtil.setBarColor(colorType: 'dark');
    }
    else {
      AppUtil.setBarColor(colorType: 'light');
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


              Gap(3.h),

              const MyHeader(
                title: 'Reset Password',
                subTitle: 'Please provide OTP sent to your registered phone number and email address'
              ),

              Gap(3.h),

              Expanded(
                child: ListView(
                  children: [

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


                        Gap(5.h),

                        Align(
                          alignment: Alignment.center,
                          child: Button(
                            onPressed: () => submit(),
                            text: "Verify",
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
