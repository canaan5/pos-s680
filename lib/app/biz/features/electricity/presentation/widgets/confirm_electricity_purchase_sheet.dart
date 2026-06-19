import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gap/gap.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/theme/icons.dart';
import '../../../../core/theme/typography.dart';
import '../../../../core/widgets/primary_button.dart';

class ConfirmElectricityPurchaseSheet extends StatelessWidget {
  final double amount;
  final String meterNumber;
  final String providerName;
  final String customerName;
  final String meterType;
  final Map<String, dynamic> providerUiData;
  final VoidCallback onConfirm;
  final String senderName;
  final String senderPhone;
  final double fee;
  final String? feeDescription;

  const ConfirmElectricityPurchaseSheet({
    super.key,
    required this.amount,
    required this.meterNumber,
    required this.providerName,
    required this.customerName,
    required this.meterType,
    required this.providerUiData,
    required this.onConfirm,
    this.senderName = '',
    this.senderPhone = '',
    this.fee = 0,
    this.feeDescription,
  });

  static Future<bool?> show(
    BuildContext context, {
    required double amount,
    required String meterNumber,
    required String providerName,
    required String customerName,
    required String meterType,
    required Map<String, dynamic> providerUiData,
    String senderName = '',
    String senderPhone = '',
    double fee = 0,
    String? feeDescription,
    required VoidCallback onConfirm,
  }) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ConfirmElectricityPurchaseSheet(
        amount: amount,
        meterNumber: meterNumber,
        providerName: providerName,
        customerName: customerName,
        meterType: meterType,
        providerUiData: providerUiData,
        fee: fee,
        feeDescription: feeDescription,
        onConfirm: () {
          Navigator.pop(context, true);
          onConfirm();
        },
        senderName: senderName,
        senderPhone: senderPhone,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.neutral25,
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
          Gap(24.h),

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
                RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: '₦',
                        style: AppTypography.bodyLgBold.copyWith(
                          color: AppColors.neutralDefault,
                          fontSize: 28.sp,
                          fontFamily: 'Inter',
                        ),
                      ),
                      TextSpan(
                        text: amount
                            .toStringAsFixed(0)
                            .replaceAllMapped(
                              RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
                              (Match m) => '${m[1]},',
                            ),
                        style: AppTypography.headingH5Bold.copyWith(
                          color: AppColors.neutralDefault,
                          fontSize: 28.sp,
                        ),
                      ),
                    ],
                  ),
                ),
                Gap(8.h),
                // Fee badge
                if (fee > 0)
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 4.h,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary50,
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                    child: Text(
                      '${feeDescription ?? 'Service fee'}  •  ₦${fee.toStringAsFixed(0)}',
                      style: AppTypography.bodyXsMedium.copyWith(
                        color: AppColors.primaryDefault,
                        fontSize: 8.sp,
                      ),
                    ),
                  ),
                if (fee <= 0)
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 4.h,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary50,
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                    child: Text(
                      'No service charge',
                      style: AppTypography.bodyXsMedium.copyWith(
                        color: AppColors.primaryDefault,
                        fontSize: 8.sp,
                      ),
                    ),
                  ),
                Gap(4.h),
                // Customer Name
                Text(
                  customerName,
                  style: AppTypography.bodyXsRegular.copyWith(
                    color: AppColors.neutral300,
                  ),
                ),
              ],
            ),
          ),
          Gap(20.h),

          // Transaction Flow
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
                  iconAsset: null,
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
                  detail: '$meterNumber ($meterType)',
                  color:
                      providerUiData['color'] as Color? ??
                      AppColors.successDefault,
                  iconAsset: providerUiData['icon'] as String?,
                ),
              ],
            ),
          ),
          Gap(24.h),

          // Gradient Button
          PrimaryButton(
            label: 'Confirm Payment',
            textColor: AppColors.white,
            backgroundColor: AppColors.primaryDefault,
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
            color: color.withOpacity(isSource ? 0.2 : 0.1),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: isSource
                ? Center(child: SvgPicture.asset(AppIcons.home))
                : iconAsset != null
                ? (iconAsset.endsWith('.svg')
                      ? SvgPicture.asset(iconAsset, fit: BoxFit.contain)
                      : Image.asset(iconAsset, fit: BoxFit.contain))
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
