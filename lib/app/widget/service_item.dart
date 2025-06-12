import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

import '../provider/app.dart';
import '../provider/payment.dart';
import '../utils/app-colors.dart';
import '../utils/app-dialog.dart';
import 'services.dart';

class ServiceItem extends ConsumerWidget {
  final Map service;

  const ServiceItem({
    super.key,
    required this.service,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final app = ref.watch(appProvider);

    return Semantics(
      label: '${service['title']} service',
      button: true,
      child: GestureDetector(
        onTap: () => _handleServiceTap(context, ref, service),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(3.3.w),
              decoration: BoxDecoration(
                color: app.theme == ThemeMode.light ? bgColour : darkColor[9],
                borderRadius: BorderRadius.circular(15)
              ),
              child: SvgPicture.asset(
                service['icon'],
                colorFilter: ColorFilter.mode(service['colour'], BlendMode.srcIn),
                width: 7.7.w
              ),
            ),
            Gap(1.h),
            Text(
              service['title'],
              style: GoogleFonts.inter(
                fontSize: 14.sp,
                color: app.theme == ThemeMode.light ? darkColor[4] : darkColor[2],
                fontWeight: FontWeight.w500
              )
            )
          ],
        ),
      ),
    );
  }

  void _handleServiceTap(BuildContext context, WidgetRef ref, Map service) {
    if (service['slug'] == 'more') {
      AppDialog.openBottomSheet(
        context, 
        height: 50, 
        "All Services", 
        const ServicesWidget()
      );
    } else {
      ref.invalidate(paymentProvider);
      ref.read(paymentProvider.notifier).onService(
        service['title'], 
        service['slug']
      );
      context.push(service['link']);
    }
  }
}
