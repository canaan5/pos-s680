import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kashpay_pos/app/provider/app.dart';
import 'package:kashpay_pos/app/utils/app-colors.dart';
import 'package:responsive_sizer/responsive_sizer.dart';


class MyHeader extends StatelessWidget {
  const MyHeader({Key? key, required this.title, this.subTitle = ''}) : super(key: key);

  final String title;
  final String subTitle;

  @override
  Widget build(BuildContext context) {

    return Consumer(
      builder: (BuildContext context, WidgetRef ref, Widget? child) {

        final app = ref.watch(appProvider.notifier);

        return ListView(
          shrinkWrap: true,
          children: [

            SizedBox(height: 1.h),

            // ClashDisplay heading to mirror the business app's AppPageHeader.
            Text(title, style: TextStyle(
                fontFamily: 'ClashDisplay',
                fontWeight: FontWeight.w600,
                fontSize: 22,
                height: 1.3,
                letterSpacing: -0.48,
                color: app.isDark() ? darkColor[2] : const Color(0xFF010101),
            )),

            const SizedBox(height: 6),

            if ( subTitle.isNotEmpty )
              Text(subTitle, style: GoogleFonts.inter(
                  color: app.isDark() ? darkColor[4] : const Color(0xFF555555), fontSize: 13.sp, height: 1.4
              )),
          ],
        );
      },
    );
  }
}
