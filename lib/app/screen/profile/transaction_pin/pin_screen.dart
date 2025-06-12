import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

import '../../../provider/app.dart';
import '../../../provider/user.dart';
import '../../../utils/app-colors.dart';
import '../../../utils/app.dart';
import '../../../utils/asset.dart';
import '../../../widget/app-nav-bar.dart';


class PinScreen extends ConsumerStatefulWidget {
  const PinScreen({super.key});

  @override
  PinScreenState createState() => PinScreenState();
}

class PinScreenState extends ConsumerState<PinScreen> {


  @override
  Widget build(BuildContext context) {

    final app = ref.read(appProvider.notifier);

    if ( app.isDark() ) {
      AppUtil.setBarColor(colorType: 'dark');
    }
    else {
      AppUtil.setBarColor(colorType: 'light');
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            const AppNavBar(title: 'Transaction Pin'),

            Gap(2.h),

            Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
                  child: ListView(
                    children: [
                      _customRow(Asset.key, 'Change Pin', '/pin/change-pin'),

                      Gap(1.h),

                      _customRow(Asset.lock, 'Reset Pin', '/pin/reset-pin'),
                    ],
                  ),
                )
            ),
          ],
        ),
      ),
    );
  }

  Widget _customRow(String icon, title, page){
    final app = ref.watch(appProvider);
    return GestureDetector(
      onTap: () => {
        ref.watch(userProvider.notifier).onPinScreen('changePin'),
        context.push(page)
      },
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          color: app.theme == ThemeMode.light ? bgColour : darkColor[9],
        ),
        padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 3.h),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                SvgPicture.asset(icon, color: blueColour,),

                Gap(2.h),

                Text(title, style: GoogleFonts.manrope(
                    fontSize: 16.sp, fontWeight: FontWeight.w600
                ),)
              ],
            ),
            SvgPicture.asset(Asset.right, width: 18, color: darkColor[4])
          ],
        ),
      ),
    );
  }

}
