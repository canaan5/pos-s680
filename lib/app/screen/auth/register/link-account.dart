import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kashpay_pos/app/provider/app.dart';
import 'package:kashpay_pos/app/provider/signup.dart';
import 'package:kashpay_pos/app/utils/app-colors.dart';
import 'package:kashpay_pos/app/utils/app-dialog.dart';
import 'package:kashpay_pos/app/utils/app.dart';
import 'package:kashpay_pos/app/utils/asset.dart';
import 'package:kashpay_pos/app/widget/button.dart';
import 'package:kashpay_pos/app/widget/header.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:toastification/toastification.dart';
import 'package:url_launcher/url_launcher_string.dart';


class LinkAccountScreen extends ConsumerStatefulWidget {
  const LinkAccountScreen({super.key});

  @override
  LinkAccountState createState() => LinkAccountState();
}

class LinkAccountState extends ConsumerState<LinkAccountScreen> {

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
        padding: EdgeInsets.symmetric(horizontal: 5.w),
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              Gap(2.h),

              GestureDetector(
                  onTap: () => context.go('/landing'),
                  child: SvgPicture.asset(Asset.arrowLeft, color: app.isDark() ? bgColour : darkColor)
              ),

              Gap(1.5.h),

              const MyHeader(title: 'Link Account', subTitle: 'get started by linking your existing cashbridge account'),

              Expanded(
                child: ListView(

                  children: [

                    Gap(3.h),

                    ListView(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [

                        Text("Account Number", style: GoogleFonts.manrope(
                            color: darkColor[4], fontWeight: FontWeight.bold, fontSize: 16.sp
                        )),
                        const Gap(5),
                        TextFormField(
                          textInputAction: TextInputAction.done,
                          keyboardType: TextInputType.number,
                          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                          decoration: const InputDecoration(
                              hintText: 'Account number',
                              counterText: ''
                          ),
                          maxLength: 10,
                          onChanged: (String value) {
                              ref.read(signupProvider.notifier).onAccountNumber(value.trim());
                          },
                        ),
                      ],
                    ),

                    Gap(3.h),

                    ListView(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [

                        Text("Referral Code", style: GoogleFonts.manrope(
                            color: darkColor[4], fontWeight: FontWeight.bold, fontSize: 16.sp
                        )),
                        const Gap(5),
                        TextFormField(
                          textInputAction: TextInputAction.done,
                          keyboardType: TextInputType.number,
                          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                          decoration: const InputDecoration(
                              hintText: 'optional',
                              counterText: ''
                          ),
                          onChanged: (String value) {
                              ref.read(signupProvider.notifier).onReferralCode(value.trim());
                          },
                        ),
                      ],
                    ),

                    Gap(2.h),

                    RichText(
                      text: TextSpan(
                        text: 'By starting my application, I agree to kashpay’s ',
                        style: GoogleFonts.manrope(
                            color: app.isLight() ? darkColor : darkColor[3], fontSize: 14.sp),
                        children: <TextSpan>[
                          TextSpan(
                            recognizer: TapGestureRecognizer()..onTap = () async => await launchUrlString('https://cashbridgemfb.com/privacy-policy.html'),
                            text: ' Terms of Service',
                            style: GoogleFonts.inter(
                                color: darkColor[6], fontWeight: FontWeight.w700 ),
                          ),
                          TextSpan(
                            text: '  and',
                            style: GoogleFonts.inter(color: darkColor),
                          ),
                          TextSpan(
                            recognizer: TapGestureRecognizer()
                              ..onTap = () async => await launchUrlString('https://cashbridgemfb.com/privacy-policy.html'),
                            text: '  Privacy Policy',
                            style: GoogleFonts.inter(
                                color: darkColor[6], fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),

                    Gap(3.h),


                    Align(
                      alignment: Alignment.center,
                      child: Button(
                        onPressed: () {
                          if ( provider.accountNumber.isEmpty ) {
                            AppDialog.showToast(context, ToastificationType.error, 'Account number is required');

                            return;
                          }

                          context.push('/signup/password');
                        },
                        text: "Continue",
                        disabled: provider.accountNumber.length != 10,
                      ),
                    ),

                    Container(
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
                      margin: EdgeInsets.only(bottom: 1.h),
                      child: RichText(
                        text: TextSpan(
                          text: 'Already have an account?',
                          style: GoogleFonts.manrope(color: app.isLight() ? darkColor : darkColor[3], fontSize: 14.sp),
                          children: <TextSpan>[
                            TextSpan(
                              recognizer: TapGestureRecognizer()..onTap = () => context.go('/login'),
                              text: ' Sign In',
                              style: GoogleFonts.manrope(color: app.isDark() ? secondaryColour : tertiaryColour, fontWeight: FontWeight.w900)
                            ),
                          ],
                        ),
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
