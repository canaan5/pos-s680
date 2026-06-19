import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gap/gap.dart';

import '../../../../core/theme/colors.dart';
import '../../../../core/theme/icons.dart';
import '../../../../core/theme/typography.dart';
import '../../data/models/tv_bouquet.dart';
import 'cable_tv_provider_sheet.dart';

class CableTVBouquetSheet extends StatelessWidget {
  final List<TVBouquet> bouquets;
  final String providerName;
  final Function(TVBouquet) onSelect;

  const CableTVBouquetSheet({
    super.key,
    required this.bouquets,
    required this.providerName,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    // Find provider data to get the icon
    final providerData = CableTVProviderSheet.providers.firstWhere(
      (p) => p['name'].toString().toUpperCase() == providerName.toUpperCase(),
      orElse: () => {
        'name': providerName,
        'icon': AppIcons.monitorRecorder, // Fallback
      },
    );

    return Container(
      width: double.infinity,
      height: 650.h,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24.r),
          topRight: Radius.circular(24.r),
        ),
      ),
      padding: EdgeInsets.fromLTRB(24.w, 8.h, 24.w, 0),
      child: Column(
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
                'Plans',
                style: AppTypography.headingH7.copyWith(
                  color: AppColors.neutralDefault,
                ),
              ),
            ],
          ),
          Gap(24.h),
          Expanded(
            child: bouquets.isEmpty
                ? Center(
                    child: Text(
                      'No bouquets found',
                      style: AppTypography.bodySmRegular.copyWith(
                        color: AppColors.neutral500,
                      ),
                    ),
                  )
                : ListView.separated(
                    itemCount: bouquets.length,
                    separatorBuilder: (context, index) => Gap(12.h),
                    itemBuilder: (context, index) {
                      final bouquet = bouquets[index];
                      return GestureDetector(
                        onTap: () {
                          onSelect(bouquet);
                          Navigator.pop(context);
                        },
                        behavior: HitTestBehavior.opaque,
                        child: Container(
                          padding: EdgeInsets.symmetric(vertical: 12.h),
                          child: Row(
                            children: [
                              _buildProviderIcon(providerData),
                              Gap(12.w),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      bouquet.name,
                                      style: AppTypography.bodySmMedium
                                          .copyWith(
                                            color: AppColors.neutral700,
                                            fontSize: 14.sp,
                                          ),
                                    ),
                                    Gap(2.h),
                                    Text(
                                      '₦${bouquet.amount.toStringAsFixed(0)}', // Removing decimals as per design snippet/preference usually
                                      style: AppTypography.bodySmRegular
                                          .copyWith(
                                            color: AppColors.neutral300,
                                            fontSize: 14.sp,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(
                                Icons.chevron_right,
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

  Widget _buildProviderIcon(Map<String, dynamic> provider) {
    final String iconPath = provider['icon'] as String;
    final bool isSvg = iconPath.endsWith('.svg');

    return isSvg
        ? SvgPicture.asset(iconPath, fit: BoxFit.cover)
        : Image.asset(iconPath, fit: BoxFit.cover);
  }
}
