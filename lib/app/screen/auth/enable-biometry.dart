import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kashpay_pos/app/prefs.dart';
import 'package:kashpay_pos/app/provider/signup.dart';
import 'package:kashpay_pos/app/utils/app-colors.dart';
import 'package:kashpay_pos/app/utils/app-dialog.dart';
import 'package:kashpay_pos/app/utils/app.dart';
import 'package:kashpay_pos/app/utils/asset.dart';
import 'package:kashpay_pos/app/widget/button.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:toastification/toastification.dart';


class EnableBiometryScreen extends ConsumerStatefulWidget {
  const EnableBiometryScreen({super.key});

  @override
  EnableBiometryState createState() => EnableBiometryState();
}

class EnableBiometryState extends ConsumerState<EnableBiometryScreen> {


  @override
  Widget build(BuildContext context) {

    // Match the status bar and hardware bottom bar to the screen background.
    AppUtil.setBarColor(colorType: 'white', colorCode: Colors.white);

    return Scaffold(
      backgroundColor: Colors.white,
      body: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [

              Gap(3.h),

              Align(alignment: Alignment.centerLeft, child: SvgPicture.asset(Asset.x)),

              Gap(5.h),

              Text(Platform.isIOS ? 'Enable Face ID' : 'Biometric Access', textAlign: TextAlign.center, style: GoogleFonts.manrope(
                fontSize: 23.sp, color: darkColor, fontWeight: FontWeight.bold
              )),

              Padding(
                padding: EdgeInsets.symmetric(horizontal: 4.w),
                child: Text(Platform.isIOS ? 'Face ID is a convenient and secure method of signing into your account' : 'Face ID is a convenient and secure method of signing into your account', textAlign: TextAlign.center, style: GoogleFonts.manrope(
                    fontSize: 15.sp, color: darkColor
                )),
              ),


              Expanded(
                child: Center(
                  child: Platform.isIOS ? SvgPicture.asset(Asset.faceId) : SvgPicture.asset(Asset.biometry),
                ),
              ),

              Gap(2.h),

              Align(
                child: Button(
                  onPressed: () async {
                    Prefs.setBool(Prefs.biometryEnabled, true);

                    final signup = ref.watch(signupProvider);

                    FlutterSecureStorage storage = const FlutterSecureStorage();
                    await storage.write(
                      key: Prefs.phone,
                      value: signup.phone,
                      iOptions: AppUtil.getIOSOptions(),
                      aOptions: AppUtil.getAndroidOptions(),
                    );

                    await storage.write(
                      key: Prefs.password,
                      value: signup.password,
                      iOptions: AppUtil.getIOSOptions(),
                      aOptions: AppUtil.getAndroidOptions(),
                    );

                    AppDialog.showToast(context, ToastificationType.success, 'Biometry access enabled successfully!');

                    await Future.delayed(500.milliseconds);

                    return context.go('/');
                  },
                  text: 'Enable',
                ),
              ),

              Gap(1.h),

              Align(
                child: Button(
                  onPressed: () {
                    Prefs.setBool(Prefs.biometryEnabled, false);
                    return context.go('/');
                  },
                  text: 'Maybe Later',
                  outline: true,
                ),
              ),

              Gap(2.h),
            ],
          ),
        ),
      ),
    );
  }
}
