import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kashpay_pos/app/prefs.dart';
import 'package:kashpay_pos/app/provider/user.dart';
import 'package:kashpay_pos/app/utils/app-colors.dart';
import 'package:kashpay_pos/app/utils/app.dart';
import 'package:kashpay_pos/app/utils/asset.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

import '../provider/app-update.dart';

class LoaderScreen extends ConsumerStatefulWidget {
  const LoaderScreen({super.key});

  @override
  LoaderScreenState createState() => LoaderScreenState();
}

class LoaderScreenState extends ConsumerState<LoaderScreen> with WidgetsBindingObserver {

  FlutterSecureStorage storage = const FlutterSecureStorage();
  String? version;
  Timer? hourTimer;
  DateTime? lastPausedTime;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    ref.read(appUpdateProvider.notifier);
    setup();
  }

  // Setup method is called once during initialization
  setup() async {

    await Future.delayed(const Duration(seconds: 3));

    bool firstTime = Prefs.getBool(Prefs.firstTime, def: true);
    version = Prefs.getString(Prefs.version);

    if (firstTime) {
      context.go('/landing');
      return;
    }

    // Reinstate any cached terminal record, then hand off to the activation
    // screen, which silently re-authenticates with the stored device secret
    // (and pulls keys + opens the realtime channel) or shows the activation
    // code form if this terminal has not been activated yet.
    await ref.read(userProvider.notifier).setUser();
    if (mounted) context.go('/activate');
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    hourTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    AppUtil.setBarColor(colorType: 'primary');

    return Scaffold(
      backgroundColor: primaryColour,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15),
          child: SizedBox(
            width: 100.w,
            height: 100.h,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Gap(5.h),
                Image.asset(Asset.icon, width: 25.w, color: yellowColour),
                Gap(20.h),
                Text(
                  "Why pay more?",
                  style: GoogleFonts.manrope(
                    color: Colors.white,
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w600,
                    fontStyle: FontStyle.italic,
                    letterSpacing: 2,
                  ),
                ),
                Gap(2.h),
                Text(
                  "When you can pay less for better services.",
                  style: GoogleFonts.manrope(
                    color: Colors.white,
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w600,
                    fontStyle: FontStyle.italic,
                    letterSpacing: 2,
                  ),
                ),
                Gap(2.h),
                Container(
                  height: 5,
                  width: 10.w,
                  color: darkColor[4],
                ),
                const Spacer(),
                const SpinKitSpinningLines(
                  color: yellowColour,
                  size: 50.0,
                ),
                Gap(3.h),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10.w),
                  child: Divider(
                    color: darkColor[1],
                  ),
                ),
                Gap(1.h),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        "Cashbridge Business by Cashbridge MFB",
                        textAlign: TextAlign.center,
                        style: GoogleFonts.cabinSketch(
                          color: Colors.white,
                          fontSize: 16.sp,
                        ),
                      ),
                    ),
                  ],
                ),
                Gap(2.h),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10.w),
                  child: Divider(
                    color: darkColor[1],
                  ),
                ),
                Center(
                  child: Text(
                    "Version: ${version ?? 'Fetching...'}",
                    textAlign: TextAlign.center,
                    style: GoogleFonts.cabinSketch(
                      color: Colors.white,
                      fontSize: 16.sp,
                    ),
                  ),
                ),
                Gap(2.h),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
