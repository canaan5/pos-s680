import 'package:flutter/material.dart';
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


class Signup2Screen extends ConsumerStatefulWidget {
  const Signup2Screen({super.key});

  @override
  Signup2State createState() => Signup2State();
}

class Signup2State extends ConsumerState<Signup2Screen> {
  String gender = 'MALE';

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

              const MyHeader(title: 'Gender & Address', subTitle: 'Kindly provide your gender and address'),

              Expanded(
                child: ListView(

                  children: [

                    Gap(4.h),

                    Text("Gender", style: GoogleFonts.manrope(
                        color: darkColor[4], fontWeight: FontWeight.bold, fontSize: 16.sp
                    )),

                    Container(
                      decoration: BoxDecoration(
                          color: app.isLight() ? bgColour : darkColor[8],
                          border: Border.all(color: app.isLight() ? darkColor[2] as Color : darkColor[8] as Color),
                          borderRadius: BorderRadius.circular(7)
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: () => setState(() => gender = 'MALE'),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 500),
                                curve: Curves.decelerate,
                                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 5),
                                decoration: BoxDecoration(
                                  color: gender == 'MALE' ? tertiaryColour : darkColor[7],
                                  borderRadius: BorderRadius.circular(7)
                                ),
                                child: Center(
                                    child: Text('MALE', style: GoogleFonts.manrope(
                                        color: gender == 'MALE' ? Colors.white : darkColor,
                                        fontWeight: gender == 'MALE' ? FontWeight.bold : FontWeight.normal
                                    ))
                                ),
                              ),
                            ),
                          ),

                          Gap(2.w),

                          Expanded(
                            child: GestureDetector(
                              onTap: () => setState(() => gender = 'FEMALE'),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 500),
                                curve: Curves.decelerate,
                                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 5),
                                decoration: BoxDecoration(
                                    color: gender == 'FEMALE' ? tertiaryColour : darkColor[7],
                                    borderRadius: BorderRadius.circular(7)
                                ),
                                child: Center(
                                    child: Text('FEMALE', style: GoogleFonts.manrope(
                                        color: gender == 'FEMALE' ? Colors.white : darkColor,
                                        fontWeight: gender == 'FEMALE' ? FontWeight.bold : FontWeight.normal
                                    ))
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    Gap(3.h),

                    ListView(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        children: [
                          Gap(2.h),

                          Text("Address", style: GoogleFonts.manrope(
                              color: darkColor[4], fontWeight: FontWeight.bold, fontSize: 16.sp
                          )),

                          const Gap(5),

                          TextFormField(
                            initialValue: provider.address,
                            keyboardType: TextInputType.streetAddress,
                            onChanged: (String value) {
                              ref.read(signupProvider.notifier).onAddress(value.trim());
                            },
                            decoration: const InputDecoration(
                                fillColor: Colors.transparent,
                            ),
                          ),
                        ],
                      ),

                    Gap(3.h),

                    Align(
                      alignment: Alignment.center,
                      child: Button(
                        onPressed: () {

                          if ( gender == '' ) {
                            AppDialog.showToast(context, ToastificationType.error, 'Please select gender');

                            return;
                          }


                          if ( provider.address.isEmpty ) {
                            AppDialog.showToast(context, ToastificationType.error, 'Address is required');

                            return;
                          }

                          ref.watch(signupProvider.notifier).onGender(gender);

                          context.push('/signup/password');
                        },
                        text: "Continue",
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
