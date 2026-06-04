import 'package:animated_toggle_switch/animated_toggle_switch.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kashpay_pos/app/provider/app.dart';
import 'package:kashpay_pos/app/provider/payment.dart';
import 'package:kashpay_pos/app/utils/app-colors.dart';
import 'package:kashpay_pos/app/utils/asset.dart';
import 'package:responsive_sizer/responsive_sizer.dart';


class SaveBeneficiary extends StatelessWidget {
  const SaveBeneficiary({super.key});

  @override
  Widget build(BuildContext context) {

    return Consumer(
      builder: (BuildContext context, WidgetRef ref, Widget? child) {

        final app = ref.watch(appProvider.notifier);

        return ListTile(
          horizontalTitleGap: 7,
          leading: SvgPicture.asset(Asset.userTag),
          title: Text('Save beneficiary', style: GoogleFonts.inter(
              fontSize: 14.sp, fontWeight: FontWeight.w500, color: app.isDark() ? darkColor[2] : const Color(0xFF010101)
          )),
          contentPadding: const EdgeInsets.all(0),
          trailing: AnimatedToggleSwitch<bool>.dual(
            current: ref.watch(paymentProvider).saveBeneficiary,
            first: false,
            second: true,
            spacing: -2,
            style: ToggleStyle(
              borderColor: app.isDark() ? darkColor[7] : Colors.transparent,
            ),
            borderWidth: 2,
            height: 22,
            indicatorSize: const Size.fromWidth(20),
            onChanged: (b) => ref.read(paymentProvider.notifier).onSaveBeneficiary(b),
            styleBuilder: (b) => ToggleStyle(
              backgroundColor: b ? app.isDark() ? secondaryColour : primaryColour : darkColor.withOpacity(.2),
              indicatorColor: b ? Colors.white : darkColor[5],
              borderRadius: const BorderRadius.horizontal(
                  left: Radius.circular(50), right: Radius.circular(50)
              ),
              indicatorBorderRadius: BorderRadius.circular(50),
            ),
            iconBuilder: (value) => Icon(
              value ? Icons.check_outlined : Icons.close,
              size: 12,
              color: value ? primaryColour : Colors.white,
            ),
          ),
        );
      },
    );
  }
}
