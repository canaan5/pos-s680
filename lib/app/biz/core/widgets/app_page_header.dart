import 'package:kashpay_pos/app/biz/core/theme/icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gap/gap.dart';
import '../theme/colors.dart';
import '../theme/typography.dart';

class AppPageHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final VoidCallback? onBack;
  final bool showBack;
  final TextStyle? titleStyle;
  final Widget? trailing;

  const AppPageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.onBack,
    this.showBack = true,
    this.titleStyle,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Gap(16.h),
        if (showBack)
          Row(
            children: [
              GestureDetector(
                onTap: onBack ?? () => Navigator.pop(context),
                child: SvgPicture.asset(
                  AppIcons.arrowLeft,
                  width: 24.w,
                  height: 24.h,
                  colorFilter: const ColorFilter.mode(
                    AppColors.black,
                    BlendMode.srcIn,
                  ),
                ),
              ),
            ],
          ),
        if (showBack) Gap(16.h),
        Row(
          children: [
            Expanded(
              child: Text(
                title,
                style:
                    titleStyle ??
                    AppTypography.headingH7.copyWith(
                      color: AppColors.neutralDefault,
                    ),
              ),
            ),
            if (trailing != null) trailing!,
          ],
        ),
        if (subtitle != null) ...[
          Gap(6.h),
          Text(
            subtitle!,
            style: AppTypography.bodyXsRegular.copyWith(
              color: AppColors.neutral800,
            ),
          ),
        ],
        Gap(20.h),
      ],
    );
  }
}
