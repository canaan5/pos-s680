import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kashpay_pos/app/contract/i_user_facade.dart';
import 'package:kashpay_pos/app/di/service_locator.dart';
import 'package:kashpay_pos/app/env.dart';
import 'package:kashpay_pos/app/provider/app.dart';
import 'package:kashpay_pos/app/provider/loading.dart';
import 'package:kashpay_pos/app/provider/signup.dart';
import 'package:kashpay_pos/app/utils/app-colors.dart';
import 'package:kashpay_pos/app/utils/app-dialog.dart';
import 'package:kashpay_pos/app/utils/app.dart';
import 'package:kashpay_pos/app/utils/asset.dart';
import 'package:kashpay_pos/app/widget/button.dart';
import 'package:kashpay_pos/app/widget/header.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:toastification/toastification.dart';


class SignupPasswordScreen extends ConsumerStatefulWidget {
  const SignupPasswordScreen({super.key});

  @override
  SignupPasswordState createState() => SignupPasswordState();
}

class SignupPasswordState extends ConsumerState<SignupPasswordScreen> {

  bool hidePassword = true;
  bool hidePin = true;
  TextEditingController confirmCtrl = TextEditingController();

  Future<void> signup() async {
    final signup = ref.watch(signupProvider);


    if ( signup.pin.length != 4 ) {
      AppDialog.showToast(context, ToastificationType.error, 'PIN is required');

      return;
    }

    if ( signup.password.isEmpty ) {
      AppDialog.showToast(context, ToastificationType.error, 'Password is required');

      return;
    }

    ref.read(loadingProvider.notifier).show(context, "We are setting up your account, this will only take a moment");

    // submit
    Map<String, dynamic> payload = {
      'account_number': signup.accountNumber,
      'email': signup.email,
      'bvn': signup.bvn,
      'referral_code': signup.referralCode,
      'gender': signup.gender,
      'address': signup.address,
      'password': signup.password,
      'pin': signup.pin,
      'device' : ENV.channel,
      'device_name' : ENV.channel,
    };

    await getIt<IUserFacade>().register(payload: payload).then((response) {response
        .fold(
            (failure) {
              ref.read(loadingProvider.notifier).hide(context);

          failure.map(
              serverError: (e) {
                AppDialog.showToast(context, ToastificationType.error, e.message);
              },
              apiFailure: (e) {

                if ( e.errors != null && e.errors!.isNotEmpty ) {
                  AppDialog.showToast(context, ToastificationType.error, e.errors![e.errors!.keys.first].join('.\n'), seconds: 7);
                }
                else {
                  AppDialog.showToast(context, ToastificationType.error, e.message!);
                }
              }
          );
        },
            (success) async {
              print('success::: $success');
              ref.read(loadingProvider.notifier).hide(context);

              if ( success['success'] == true) {
                if ( success['data']['otp'] == true ) {
                  ref.read(signupProvider.notifier).onPhone(success['data']['phone']);
                  context.go('/signup/verify');
                }
                else {
                  context.go('/login');
                }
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

    final provider = ref.watch(signupProvider);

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
                  child: SvgPicture.asset(Asset.arrowLeft),
                onTap: () => context.pop(),
              ),

              Gap(1.5.h),

              const MyHeader(title: 'Password & PIN', subTitle: 'Create a safe, strong and secured password and 4 digit transaction PIN'),

              Expanded(
                child: ListView(

                  children: [

                    Gap(4.h),

                    ListView(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [

                        Text("Password", style: GoogleFonts.manrope(
                            color: darkColor[4], fontWeight: FontWeight.bold, fontSize: 16.sp
                        )),
                        const Gap(5),
                        TextFormField(
                          textInputAction: TextInputAction.next,
                          keyboardType: TextInputType.text,
                          obscureText: hidePassword,
                          decoration: InputDecoration(
                              hintText: 'Minimum of 6 characters',
                              prefixIcon: Icon(Icons.password_outlined, color: darkColor[4]),
                              suffixIcon: GestureDetector(
                                  onTap: () => setState(() => hidePassword = !hidePassword),
                                  child: Icon(Icons.remove_red_eye_sharp, color: hidePassword ? darkColor[6] : darkColor[2])
                              )
                          ),
                          onChanged: (String value) => ref.read(signupProvider.notifier).onPassword(value.trim()),
                        ),
                      ],
                    ),

                    Gap(3.h),


                    ListView(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [

                        Text("Transaction PIN", style: GoogleFonts.manrope(
                            color: darkColor[4], fontWeight: FontWeight.bold, fontSize: 16.sp
                        )),
                        const Gap(5),
                        TextFormField(
                          textInputAction: TextInputAction.done,
                          keyboardType: TextInputType.number,
                          obscureText: hidePin,
                          maxLength: 4,
                          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                          decoration: InputDecoration(
                              hintText: '4 digits',
                              counterText: '',
                              prefixIcon: Icon(Icons.pin, color: darkColor[4]),
                              suffixIcon: GestureDetector(
                                  onTap: () => setState(() => hidePin = !hidePin),
                                  child: Icon(Icons.remove_red_eye_sharp, color: hidePin ? darkColor[6] : darkColor[2])
                              )
                          ),
                          onChanged: (String value) => ref.read(signupProvider.notifier).onPin(value.trim()),
                        ),
                      ],
                    ),

                    Gap(4.h),

                    Align(
                      alignment: Alignment.center,
                      child: Button(
                        onPressed: () => signup(),
                        text: "Continue",
                        disabled: provider.pin.isEmpty,
                      ),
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
