import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kashpay_pos/app/provider/app.dart';
import 'package:kashpay_pos/app/utils/app-colors.dart';
import 'package:kashpay_pos/app/utils/asset.dart';
import 'package:responsive_sizer/responsive_sizer.dart';


class AppModalWidget extends StatelessWidget {
  const AppModalWidget({required this.title, required this.child, this.height = 50, this.canUpdateApp = false, Key? key}) : super(key: key);

  final String title;
  final Widget child;
  final double height;
  final bool canUpdateApp;

  @override
  Widget build(BuildContext context) {

    return Consumer(
      builder: (BuildContext context, WidgetRef ref, Widget? ch) {
        final app = ref.watch(appProvider.notifier);

        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 3, sigmaY: 3),
          child: Container(
            width: 100.w,
            height: height.h,
            decoration: BoxDecoration(
              color: app.isDark() ? darkColor[9] : bgColour,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(24)
              ),
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 15),
                  margin: EdgeInsets.only(bottom: 1.h),
                  child: Column(
                    children: [

                      Gap(1.h),

                      Align(
                        child: Container(
                          width: 40, height: 6,
                          decoration: BoxDecoration(
                            color: app.isDark() ? darkColor[7] : darkColor[1],
                            borderRadius: BorderRadius.circular(35)
                          ),
                        ),
                      ),

                      Gap(1.h),

                      Row(
                          children: [
                            Expanded(
                              child: Text(title.toUpperCase(), style: GoogleFonts.manrope(
                                  color: app.isDark() ? darkColor[2] : darkColor, fontWeight: FontWeight.bold, fontSize: 17.sp
                              )),
                            ),

                            if ( !canUpdateApp )
                              IconButton(
                                  icon: SvgPicture.asset(app.isDark() ? Asset.closeDark : Asset.closeLight),
                                  onPressed: () => context.pop()
                              )
                          ]
                      ),
                    ],
                  ),
                ),

                Expanded(child: child)
              ],
            ),
          ),
        );
      },
    );
  }
}
