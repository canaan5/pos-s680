import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gap/gap.dart';

import '../../../../core/theme/colors.dart';
import '../../../../core/theme/icons.dart';
import '../../../../core/theme/typography.dart';
import '../../data/models/responses/electricity_provider_response.dart';

class ElectricityProviderSheet extends StatelessWidget {
  final Function(ElectricityProvider) onSelect;
  final List<ElectricityProvider> providers;

  const ElectricityProviderSheet({
    super.key,
    required this.onSelect,
    required this.providers,
  });

  // Static list for UI properties (colors/icons) mapping
  // We match by code or name from the API response
  static final Map<String, Map<String, dynamic>> providerUiData = {
    'ikeja': {'color': const Color(0xFFF37521), 'icon': AppIcons.electricity},
    'eko': {'color': const Color(0xFFA020F0), 'icon': AppIcons.electricity},
    'abuja': {'color': const Color(0xFF00C853), 'icon': AppIcons.electricity},
    'ibadan': {'color': const Color(0xFFD50000), 'icon': AppIcons.electricity},
    'enugu': {'color': const Color(0xFFFF6D00), 'icon': AppIcons.electricity},
    'ph': {'color': const Color(0xFF2962FF), 'icon': AppIcons.electricity},
    'jos': {'color': const Color(0xFF00BFA5), 'icon': AppIcons.electricity},
    'kaduna': {'color': const Color(0xFF6200EA), 'icon': AppIcons.electricity},
    'kano': {'color': const Color(0xFFC51162), 'icon': AppIcons.electricity},
    'aple': {'color': const Color(0xFFFFAB00), 'icon': AppIcons.electricity},
    'benin': {'color': const Color(0xFF304FFE), 'icon': AppIcons.electricity},
    'yola': {'color': const Color(0xFF0091EA), 'icon': AppIcons.electricity},
  };

  static Map<String, dynamic> getProviderUi(String code) {
    // Normalize code to lower case for matching
    final key = code.toLowerCase();
    return providerUiData[key] ??
        {
          'color': AppColors.neutral300,
          'icon': AppIcons.electricity, // Fallback icon
        };
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      constraints: BoxConstraints(maxHeight: 0.85.sh),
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
                'Electricity Providers',
                style: AppTypography.headingH7.copyWith(
                  color: AppColors.neutralDefault,
                ),
              ),
            ],
          ),
          Gap(24.h),
          if (providers.isEmpty)
            Center(
              child: Padding(
                padding: EdgeInsets.all(24.w),
                child: const CircularProgressIndicator(),
              ),
            )
          else
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                physics: const BouncingScrollPhysics(),
                itemCount: providers.length,
                separatorBuilder: (context, index) => Gap(12.h),
                itemBuilder: (context, index) {
                  final provider = providers[index];
                  final uiData = getProviderUi(provider.code);

                  return GestureDetector(
                    onTap: () {
                      onSelect(provider);
                      Navigator.pop(context);
                    },
                    behavior: HitTestBehavior.opaque,
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 8.h),
                      child: Row(
                        children: [
                          _buildProviderIcon(uiData),
                          Gap(12.w),
                          Expanded(
                            child: Text(
                              provider.name,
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
            ),
          Gap(24.h),
        ],
      ),
    );
  }

  Widget _buildProviderIcon(Map<String, dynamic> uiData) {
    final String iconPath = uiData['icon'] as String;
    final bool isSvg = iconPath.endsWith('.svg');

    return ClipRRect(
      borderRadius: BorderRadius.circular(40.r),
      child: Container(
        width: 40.w,
        height: 40.w,
        decoration: BoxDecoration(
          color: (uiData['color'] as Color).withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        padding: EdgeInsets.all(8.w),
        child: isSvg
            ? SvgPicture.asset(iconPath, fit: BoxFit.contain)
            : Image.asset(iconPath, fit: BoxFit.contain),
      ),
    );
  }
}
