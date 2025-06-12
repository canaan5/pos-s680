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

            SizedBox(height: 2.h),

            Text(title, style: GoogleFonts.manrope(
                color: app.isDark() ? darkColor[2] : darkColor, fontWeight: FontWeight.w700, fontSize: 23.sp, height: 1.2
            )),

            const SizedBox(height: 5),

            if ( subTitle.isNotEmpty )
              Text(subTitle, style: GoogleFonts.manrope(
                  color: app.isDark() ? darkColor[4] : darkColor[4], fontSize: 16.sp
              )),
          ],
        );
      },
    );
  }
}
