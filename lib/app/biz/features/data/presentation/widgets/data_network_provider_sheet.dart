import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gap/gap.dart';

import '../../../../core/theme/colors.dart';
import '../../../../core/theme/icons.dart';
import '../../../../core/theme/typography.dart';

class DataNetworkProviderSheet extends StatelessWidget {
  final Function(String) onSelect;

  const DataNetworkProviderSheet({super.key, required this.onSelect});

  static const List<Map<String, dynamic>> providers = [
    {
      'name': 'MTN',
      'color': Color(0xFFFFCC00),
      'icon': AppIcons.mtn,
      'textColor': AppColors.black,
    },
    {
      'name': 'GLO',
      'color': Color(0xFF56B148),
      'icon': AppIcons.glo,
      'textColor': AppColors.white,
    },
    {
      'name': 'Airtel',
      'color': Color(0xFFDB0914), // Airtel Red
      'icon': AppIcons.airtel,
      'textColor': AppColors.white,
    },
    {
      'name': '9MOBILE',
      'color': Color(0xFF006E53), // 9Mobile Green
      'icon': AppIcons.nineMobile,
      'textColor': AppColors.white,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24.r),
          topRight: Radius.circular(24.r),
        ),
      ),
      padding: EdgeInsets.fromLTRB(24.w, 8.h, 24.w, 24.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 37.w,
              height: 5.h,
              decoration: BoxDecoration(
                color: AppColors.neutral300,
                borderRadius: BorderRadius.circular(100.r),
              ),
            ),
          ),
          Gap(24.h),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: SvgPicture.asset(
                  AppIcons.arrowLeft,
                  colorFilter: const ColorFilter.mode(
                    AppColors.black,
                    BlendMode.srcIn,
                  ),
                ),
              ),
              Gap(16.w),
              Text(
                'Network Providers',
                style: AppTypography.headingH7.copyWith(
                  color: AppColors.neutralDefault,
                ),
              ),
            ],
          ),
          Gap(24.h),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: providers.length,
            separatorBuilder: (context, index) => Gap(12.h),
            itemBuilder: (context, index) {
              final provider = providers[index];
              return GestureDetector(
                onTap: () {
                  onSelect(provider['name'] as String);
                  Navigator.pop(context);
                },
                behavior: HitTestBehavior.opaque,
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 8.h),
                  child: Row(
                    children: [
                      _buildProviderIcon(provider),
                      Gap(12.w),
                      Expanded(
                        child: Text(
                          provider['name'] as String,
                          style: AppTypography.bodySmMedium.copyWith(
                            color: AppColors.neutral700,
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.keyboard_arrow_right,
                        color: AppColors.neutral400,
                        size: 20,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          Gap(24.h), // Bottom padding safe area or extra spacing
        ],
      ),
    );
  }

  Widget _buildProviderIcon(Map<String, dynamic> provider) {
    final String iconPath = provider['icon'] as String;
    final bool isSvg = iconPath.endsWith('.svg');

    return Container(
      width: 40.w,
      height: 40.w,
      decoration: BoxDecoration(
        color: (provider['color'] as Color).withValues(alpha: 0.1),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Container(
          width: 31.5.w,
          height: 31.5.w,
          decoration: BoxDecoration(
            color: provider['color'] as Color,
            shape: BoxShape.circle,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(31.5.r),
            child: isSvg
                ? SvgPicture.asset(iconPath, fit: BoxFit.cover)
                : Image.asset(iconPath, fit: BoxFit.cover),
          ),
        ),
      ),
    );
  }
}
