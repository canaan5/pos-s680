import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gap/gap.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/theme/icons.dart';
import '../../../../core/theme/typography.dart';
import '../../../../core/widgets/primary_button.dart';

class AirtimeConfirmationSheet extends StatelessWidget {
  final double amount;
  final String phoneNumber;
  final String providerName;
  final Map<String, dynamic> providerData;
  final VoidCallback onConfirm;
  final String senderName;
  final String senderPhone;

  const AirtimeConfirmationSheet({
    super.key,
    required this.amount,
    required this.phoneNumber,
    required this.providerName,
    required this.providerData,
    required this.onConfirm,
    this.senderName = '', // Default
    this.senderPhone = '', // Default
  });

  static Future<bool?> show(
    BuildContext context, {
    required double amount,
    required String phoneNumber,
    required String providerName,
    required Map<String, dynamic> providerData,
    String senderName = '',
    String senderPhone = '',
  }) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AirtimeConfirmationSheet(
        amount: amount,
        phoneNumber: phoneNumber,
        providerName: providerName,
        providerData: providerData,
        onConfirm: () => Navigator.pop(context, true),
        senderName: senderName,
        senderPhone: senderPhone,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.neutral25, // Updated background
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24.r),
          topRight: Radius.circular(24.r),
        ),
      ),
      padding: EdgeInsets.fromLTRB(
        24.w,
        8.h,
        24.w,
        24.h + MediaQuery.of(context).padding.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Drag handle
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

          // Header
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  width: 40.w,
                  height: 40.w,
                  decoration: const BoxDecoration(
                    color: AppColors.white,
                    shape: BoxShape.circle,
                  ),
                  padding: EdgeInsets.all(8.w),
                  child: SvgPicture.asset(
                    AppIcons.arrowLeft,
                    colorFilter: const ColorFilter.mode(
                      AppColors.black,
                      BlendMode.srcIn,
                    ),
                  ),
                ),
              ),
              Gap(24.h),
              Text(
                'Confirm Transaction',
                style: AppTypography.headingH7.copyWith(
                  color: AppColors.neutralDefault,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          Gap(24.h), // Spacing reduced to match mock roughly
          // Amount Section
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Column(
              children: [
                Text(
                  'Amount',
                  style: AppTypography.bodyXsMedium.copyWith(
                    color: AppColors.neutral300,
                  ),
                ),
                Gap(4.h),
                // ₦1,000 style
                RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: '₦',
                        style: AppTypography.bodyLgBold.copyWith(
                          color: AppColors.neutralDefault,
                          fontSize: 28.sp, // Custom 28px
                          fontFamily: 'Inter',
                        ),
                      ),
                      TextSpan(
                        text: amount
                            .toStringAsFixed(0)
                            .replaceAllMapped(
                              RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
                              (Match m) => '${m[1]},',
                            ), // Comma formatting
                        style: AppTypography.headingH5Bold.copyWith(
                          color: AppColors.neutralDefault,
                          fontSize: 28.sp, // Force 28px
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Gap(20.h),

          // Transaction Flow (Source -> Dest)
          Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Column(
              children: [
                // Source
                _buildFlowItem(
                  isSource: true,
                  name: senderName,
                  detail: senderPhone,
                  color: AppColors.primaryDefault,
                  iconAsset: null, // Default Logo placeholder
                ),
                Gap(15.h),
                // Arrow Down
                Row(
                  children: [
                    SizedBox(
                      width: 40.w,
                      child: Center(
                        child: SvgPicture.asset(AppIcons.doubleArrowDown),
                      ),
                    ),
                    Expanded(
                      child: Divider(color: AppColors.neutral25, height: 1),
                    ),
                  ],
                ),
                Gap(15.h),
                // Destination
                _buildFlowItem(
                  isSource: false,
                  name: providerName,
                  detail: phoneNumber,
                  color:
                      providerData['color'] as Color? ??
                      AppColors.successDefault,
                  iconAsset: providerData['icon'] as String?,
                ),
              ],
            ),
          ),
          Gap(24.h),

          // Gradient Button
          // Gradient Button
          PrimaryButton(
            label: 'Confirm Payment',
            textColor: AppColors.white,
            backgroundColor: AppColors.primaryDefault, // Fallback
            onPressed: onConfirm,
          ),
        ],
      ),
    );
  }

  Widget _buildFlowItem({
    required bool isSource,
    required String name,
    required String detail,
    required Color color,
    String? iconAsset,
  }) {
    return Row(
      children: [
        // Icon Circle
        Container(
          width: 40.w,
          height: 40.w,
          decoration: BoxDecoration(
            color: color.withValues(alpha: isSource ? 0.2 : 0.1),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: isSource
                ? Center(
                    child: SvgPicture.asset(AppIcons.home),
                  ) // Using 'home' as placeholder for logo if specific logo asset not ready, or circle
                // Actually the design shows a specific logo group. I'll use a generic icon or container for now.
                : iconAsset != null
                ? (iconAsset.endsWith('.svg')
                      ? SvgPicture.asset(iconAsset, fit: BoxFit.cover)
                      : Image.asset(iconAsset, fit: BoxFit.cover))
                : const SizedBox(),
          ),
        ),
        Gap(12.w),
        // Text Info
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: AppTypography.bodySmMedium.copyWith(
                  color: AppColors.neutral700,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                detail,
                style: AppTypography.bodySmRegular.copyWith(
                  color: AppColors.neutral200,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
