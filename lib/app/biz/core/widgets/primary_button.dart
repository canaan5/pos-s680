import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../theme/colors.dart';
import '../theme/typography.dart';
import '../theme/radius.dart';

class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final Color? backgroundColor;
  final Color? textColor;
  final double? width;
  final double? height;
  final Gradient? gradient;
  final EdgeInsetsGeometry? margin;

  const PrimaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.backgroundColor,
    this.textColor,
    this.width,
    this.height,
    this.gradient,
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    // Default Gradient from Figma Node 2745:27667
    final defaultGradient = LinearGradient(
      begin: Alignment.topCenter,
      end: const Alignment(0, 4.72), // Matches 286% length
      colors: [
        const Color(0xFFEC3F13), // primary/default
        const Color(0xFF9F2022).withValues(alpha: 0.55),
      ],
    );

    // Determine effective gradient
    Gradient? effectiveGradient =
        gradient ?? (backgroundColor == null ? defaultGradient : null);

    // If disabled, mix white (60% opacity) into the gradient or background color
    if (onPressed == null) {
      if (effectiveGradient is LinearGradient) {
        effectiveGradient = LinearGradient(
          begin: effectiveGradient.begin,
          end: effectiveGradient.end,
          stops: effectiveGradient.stops,
          tileMode: effectiveGradient.tileMode,
          transform: effectiveGradient.transform,
          colors: effectiveGradient.colors.map((c) {
            return Color.alphaBlend(Colors.white.withValues(alpha: 0.6), c);
          }).toList(),
        );
      } else if (backgroundColor != null) {
        // If it was a solid background color
        effectiveGradient = null;
      }
    }

    // Calculate effective solid color if gradient is null
    Color? effectiveBackgroundColor =
        backgroundColor ?? AppColors.primaryDefault;
    if (onPressed == null && effectiveGradient == null) {
      effectiveBackgroundColor = Color.alphaBlend(
        Colors.white.withValues(alpha: 0.6),
        effectiveBackgroundColor,
      );
    }

    return Container(
      margin: margin,
      width: width ?? double.infinity,
      height: height ?? 48.h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32.r),
        gradient: effectiveGradient,
        color: effectiveGradient == null ? effectiveBackgroundColor : null,
      ),
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          foregroundColor: textColor ?? AppColors.neutralWhite,
          shadowColor: Colors.transparent,
          disabledBackgroundColor: Colors.transparent,
          disabledForegroundColor: textColor ?? AppColors.neutralWhite,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(32.r),
          ),
          elevation: 0,
          // Self-contained: ignore theme padding/min-size so the label always
          // fits inside the Container's height regardless of the global theme.
          padding: EdgeInsets.zero,
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        child: isLoading
            ? SizedBox(
                height: 24.h,
                width: 24.h,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    textColor ?? AppColors.neutralWhite,
                  ),
                ),
              )
            : Text(
                label,
                style: AppTypography.bodyMdMedium.copyWith(
                  color: textColor ?? AppColors.neutralWhite,
                  fontSize: 16.sp,
                ),
              ),
      ),
    );
  }
}

class SecondaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final Color? backgroundColor;
  final Color? textColor;
  final double? width;
  final double? height;
  final EdgeInsetsGeometry? margin;

  const SecondaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.backgroundColor,
    this.textColor,
    this.width,
    this.height,
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width ?? double.infinity,
      height: height ?? 48.h,
      margin: margin,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor:
              backgroundColor ??
              const Color(0xFFF5E9E9), // Light primary/neutral mix
          foregroundColor: textColor ?? AppColors.primary900,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(AppRadius.xl),
          ),
          padding: EdgeInsets.zero,
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        child: Text(
          label,
          style: AppTypography.bodyMdMedium.copyWith(
            color: textColor ?? AppColors.primary900,
            fontSize: 16.sp,
          ),
        ),
      ),
    );
  }
}
