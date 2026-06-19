import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gap/gap.dart';

import '../../../../core/theme/colors.dart';
import '../../../../core/theme/icons.dart';
import '../../../../core/theme/typography.dart';

class CableTVProviderSheet extends StatelessWidget {
  final Function(String) onSelect;

  const CableTVProviderSheet({super.key, required this.onSelect});

  static const List<Map<String, dynamic>> providers = [
    {
      'name': 'DSTV',
      'color': Color(0xFF007DC5), // DSTV Blue
      'icon': AppIcons.dstv,
      'textColor': AppColors.white,
    },
    {
      'name': 'GOTV',
      'color': Color(0xFFEA3827), // GOTV Red (similar to Airtel)
      'icon': AppIcons.gotv,
      'textColor': AppColors.white,
    },
    {
      'name': 'STARTIMES',
      'color': Color(0xFFF37521), // Startimes Orange
      'icon': AppIcons.starttimes, // Note strict mapping to AppIcons property
      'textColor': AppColors.white,
    },
    {
      'name': 'SHOWMAX',
      'color': Color(0xFFE5007D), // Showmax Magenta
      'icon':
          AppIcons.monitorRecorder, // Fallback as no Showmax icon in AppIcons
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
                'TV Providers',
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
          Gap(24.h),
        ],
      ),
    );
  }

  Widget _buildProviderIcon(Map<String, dynamic> provider) {
    final String iconPath = provider['icon'] as String;
    final bool isSvg = iconPath.endsWith('.svg');

    return ClipRRect(
      borderRadius: BorderRadius.circular(40.r),
      child: isSvg
          ? SvgPicture.asset(iconPath, fit: BoxFit.cover)
          : Image.asset(iconPath, fit: BoxFit.cover),
    );
  }
}
