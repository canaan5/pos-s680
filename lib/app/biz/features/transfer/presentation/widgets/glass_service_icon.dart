import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../core/theme/radius.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/widgets/glass_card.dart';

class GlassServiceIcon extends StatelessWidget {
  final String? iconPath;
  final Widget? icon;
  final double size;
  final double iconSize;
  final Color? tintColor;
  final BorderRadius? borderRadius;

  const GlassServiceIcon({
    super.key,
    this.iconPath,
    this.icon,
    this.size = 55.0,
    this.iconSize = 24.0,
    this.tintColor,
    this.borderRadius,
  }) : assert(
         iconPath != null || icon != null,
         'Either iconPath or icon must be provided',
       );

  @override
  Widget build(BuildContext context) {
    return GlassCard.glass(
      width: size.w,
      height: size.w,
      borderRadius: borderRadius ?? BorderRadius.all(AppRadius.md), // 16.r
      padding: EdgeInsets.all(AppSpacing.xs.w),
      opacity: 0.12,
      child: Center(
        child:
            icon ??
            (iconPath!.endsWith('.svg')
                ? SvgPicture.asset(
                    iconPath!,
                    width: iconSize.w,
                    height: iconSize.h,
                    colorFilter: tintColor != null
                        ? ColorFilter.mode(tintColor!, BlendMode.srcIn)
                        : null,
                  )
                : Image.asset(
                    iconPath!,
                    width: iconSize.w,
                    height: iconSize.h,
                  )),
      ),
    );
  }
}
