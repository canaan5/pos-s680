import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kashpay_pos/app/provider/app.dart';
import 'package:kashpay_pos/app/utils/app-colors.dart';
import 'package:kashpay_pos/app/utils/asset.dart';
import 'package:responsive_sizer/responsive_sizer.dart';


class AppNavBar extends StatelessWidget {
  const AppNavBar({required this.title, this.colour, this.icon, this.rightIcon, this.onTap, this.showIcon = true, Key? key}) : super(key: key);

  final String title;
  final Color? colour;
  final Widget? icon;
  final Widget? rightIcon;
  final VoidCallback? onTap;
  final bool showIcon;

  @override
  Widget build(BuildContext context) {


    return Consumer(
      builder: (BuildContext context, WidgetRef ref, Widget? child) {

        ThemeMode theme = ref.watch(appProvider).theme;
        var finalColour = colour ?? (theme == ThemeMode.dark ? darkColor[3] : darkColor);

        return SafeArea(
          child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              color: theme == ThemeMode.dark ? darkColor : Colors.white,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  if ( showIcon )
                    InkWell(
                        onTap: onTap ?? () => context.canPop() ? context.pop() : context.go('/'),
                        child: icon ?? SvgPicture.asset(Asset.arrowLeft, color: finalColour)
                    ),

                  Expanded(
                    child: Text(title, textAlign: TextAlign.center, style: GoogleFonts.manrope(
                        fontSize: 17.sp, fontWeight: FontWeight.bold, color: finalColour
                    )),
                  ),

                  if ( rightIcon != null )
                    rightIcon!
                ],
              )
          ),
        );
      },
    );
  }
}
