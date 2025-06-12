import 'dart:math';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kashpay_pos/app/utils/app-colors.dart' as C;
import 'package:kashpay_pos/app/utils/app-colors.dart';import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:simple_shadow/simple_shadow.dart';

class Button extends StatelessWidget {
  final GestureTapCallback onPressed;
  final String text;
  final Color? colour;
  final Widget? icon;
  final Color darkColor;
  bool outline = false;
  bool block = true;
  bool disabled = false;
  final double size;
  final BorderSide? side;
  final double height;
  double? textSize = 16.sp;

  Button({super.key,
    required this.onPressed,
    required this.text,
    this.colour = primaryColour,
    this.icon,
    this.darkColor = Colors.white,
    this.outline = false,
    this.block = true,
    this.disabled = false,
    this.size = 200,
    this.side,
    this.height = 48,
    this.textSize
  });

  @override
  Widget build(BuildContext context) {

    return SimpleShadow(
      opacity: outline || disabled ? 0 : 0.2,
      color: darkColor,   
      offset: const Offset(0, 2),
      sigma: 1,
      child: SizedBox(
        width: block == true ? max(MediaQuery.of(context).size.width - 40, 0) : size,
        height: height,
        child: TextButton(
          onPressed: disabled ? null : onPressed,
          style: TextButton.styleFrom(
              backgroundColor: outline ? Colors.white : disabled ? colour == primaryColour ? primaryColour[3] : colour : colour,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
                // side: side == null ? BorderSide.none : side!
                side: outline ? BorderSide(color: colour!.withOpacity(.2), width: 1) : BorderSide.none,
              )
          ),

          child: icon != null ?
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[

                icon!,

                const SizedBox(width: 12),

                Align(
                  alignment: Alignment.center,
                  child: Text("$text  ",
                      style: GoogleFonts.manrope(
                        letterSpacing: 1,
                        fontWeight: FontWeight.w700,
                        color: outline ? colour : disabled ? darkColor == Colors.white ? Colors.white : darkColor : darkColor,
                        fontSize: textSize
                      )
                  ),
                ),
              ],
            )
              :
          Center(
            child: Text(
                text, style: GoogleFonts.manrope(
                letterSpacing: 1,
                fontWeight: FontWeight.w700,
                color: outline ? colour : disabled ? darkColor == Colors.white ? C.darkColor[2] : darkColor : darkColor, fontSize: textSize
            )),
          ),
        ),
      ),
    );
  }
}
