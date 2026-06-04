import 'dart:math';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kashpay_pos/app/utils/app-colors.dart';

/// Primary action button, styled to match the Cashbridge Business app:
/// a rounded (32) orange→deep-red gradient pill with a white label. The
/// constructor API is unchanged so existing callers keep working; `outline`
/// renders the light secondary variant.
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
  double? textSize = 16;

  Button({
    super.key,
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
    this.textSize,
  });

  // Business primary gradient (Figma node 2745:27667).
  static const Color _gradStart = Color(0xFFEC3F13); // primary/default
  static const Color _gradEnd = Color(0xFF9F2022);
  static const Color _secondaryBg = Color(0xFFF5E9E9); // light primary mix
  static const Color _secondaryFg = Color(0xFF631A08); // primary900

  @override
  Widget build(BuildContext context) {
    final width = block ? max(MediaQuery.of(context).size.width - 40, 0.0) : size;

    final label = Text(
      text,
      style: GoogleFonts.inter(
        fontSize: textSize ?? 16,
        fontWeight: FontWeight.w600,
        color: outline ? _secondaryFg : Colors.white,
      ),
    );

    final child = icon != null
        ? Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [icon!, const SizedBox(width: 10), label],
          )
        : Center(child: label);

    // Secondary / outline variant — light primary background, no gradient.
    if (outline) {
      return SizedBox(
        width: width,
        height: height,
        child: ElevatedButton(
          onPressed: disabled ? null : onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: _secondaryBg,
            foregroundColor: _secondaryFg,
            elevation: 0,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(32),
            ),
            padding: EdgeInsets.zero,
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: child,
        ),
      );
    }

    // Primary gradient variant. Disabled blends white into the gradient so the
    // pill reads as inactive without losing its shape.
    List<Color> colors = const [_gradStart, _gradEnd];
    if (disabled) {
      colors = colors
          .map((c) => Color.alphaBlend(Colors.white.withValues(alpha: 0.6), c))
          .toList();
    }

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: const Alignment(0, 4.72),
          colors: colors,
        ),
      ),
      child: ElevatedButton(
        onPressed: disabled ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.white,
          shadowColor: Colors.transparent,
          disabledBackgroundColor: Colors.transparent,
          disabledForegroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(32),
          ),
          padding: EdgeInsets.zero,
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        child: child,
      ),
    );
  }
}
