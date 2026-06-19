import 'dart:ui';
import 'package:flutter/material.dart';
import '../theme/radius.dart';

class GlassCard extends StatelessWidget {
  final Widget child;
  final BorderRadius? borderRadius;
  final double? width;
  final double? height;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;
  final double opacity;
  final double blur;
  final Color? borderColor;
  final double borderWidth;
  final LinearGradient? gradient;

  const GlassCard._({
    super.key,
    required this.child,
    this.borderRadius,
    this.width,
    this.height,
    this.padding,
    this.margin,
    this.onTap,
    this.opacity = 0.1,
    this.borderColor,
    this.blur = 16.0,
    this.borderWidth = 1.5,
    this.gradient,
  });

  /// The standard "Frosted Glass" card.
  /// Used for Balance Cards, Transaction Lists, and secondary containers.
  /// Default opacity: 0.1
  factory GlassCard.glass({
    Key? key,
    required Widget child,
    BorderRadius? borderRadius,
    double? width,
    double? height,
    EdgeInsetsGeometry? padding,
    EdgeInsetsGeometry? margin,
    VoidCallback? onTap,
    double opacity = 0.1,
    Color? borderColor,
    double blur = 16.0,
    double borderWidth = 1.5,
    LinearGradient? gradient,
  }) {
    return GlassCard._(
      key: key,
      child: child,
      borderRadius: borderRadius,
      width: width,
      height: height,
      padding: padding,
      margin: margin,
      onTap: onTap,
      opacity: opacity,
      borderColor: borderColor,
      blur: blur,
      borderWidth: borderWidth,
      gradient: gradient,
    );
  }

  /// A more solid "Frosted White" card.
  /// Used for primary content blocks (Inputs, Details) where contrast is key.
  /// Default opacity: 0.65
  factory GlassCard.white({
    Key? key,
    required Widget child,
    BorderRadius? borderRadius,
    double? width,
    double? height,
    EdgeInsetsGeometry? padding,
    EdgeInsetsGeometry? margin,
    VoidCallback? onTap,
    double opacity = 0.65,
    Color? borderColor,
    double blur = 16.0,
    double borderWidth = 1.5,
    LinearGradient? gradient,
  }) {
    return GlassCard._(
      key: key,
      child: child,
      borderRadius: borderRadius,
      width: width,
      height: height,
      padding: padding,
      margin: margin,
      onTap: onTap,
      opacity: opacity, // Revised standard from 0.85 to 0.65
      borderColor: borderColor,
      blur: blur,
      borderWidth: borderWidth,
      gradient: gradient,
    );
  }

  @override
  Widget build(BuildContext context) {
    final radius =
        borderRadius ?? BorderRadius.all(AppRadius.xl); // Standard 24px

    Widget card = ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          width: width,
          height: height,
          padding: padding,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: opacity),
            borderRadius: radius,
            border: Border.all(
              color: borderColor ?? Colors.white.withValues(alpha: 0.3),
              width: borderWidth,
            ),
            gradient: gradient,
          ),
          child: child,
        ),
      ),
    );

    if (margin != null) {
      card = Padding(padding: margin!, child: card);
    }

    if (onTap != null) {
      return GestureDetector(onTap: onTap, child: card);
    }

    return card;
  }
}
