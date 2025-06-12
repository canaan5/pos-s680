import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:kashpay_pos/app/provider/app.dart';
import 'package:kashpay_pos/app/utils/app-colors.dart';
import 'package:kashpay_pos/app/utils/ui.dart';


class ServicesWidget extends ConsumerStatefulWidget {
  const ServicesWidget({Key? key}) : super(key: key);

  @override
  ServicesState createState() => ServicesState();
}

class ServicesState extends ConsumerState<ServicesWidget> {

  List<Map> services = [];

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {

    services = UIUtil.services();

    final app = ref.watch(appProvider.notifier);

    return GridView.builder(
      itemCount: services.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
      ),
      itemBuilder: (ctx, i) {
        Map service = services[i];

        return GestureDetector(
          onTap: () {
            context.pop();
            context.push(service['link']);
          },
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                padding: EdgeInsets.all(3.3.w),
                decoration: BoxDecoration(
                    color: app.isDark() ? darkColor : bgColour,
                    borderRadius: BorderRadius.circular(15)
                ),
                child: SvgPicture.asset(service['icon'], color: service['colour'], width: 7.7.w),
              ),

              Gap(1.h),

              Text(service['title'], style: GoogleFonts.inter(
                  fontSize: 14.sp, color: app.isDark() ? darkColor[2] : darkColor[4], fontWeight: FontWeight.w500
              ))
            ],
          ).animate(
            delay: 100.seconds,
            onPlay: (ctrl) => ctrl.repeat(max: 2),
          ).shake(duration: 1000.ms),
        );
      },
    );
  }
}
