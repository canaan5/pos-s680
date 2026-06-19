import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gap/gap.dart';

import 'package:kashpay_pos/app/biz/core/theme/colors.dart';
import 'package:kashpay_pos/app/biz/core/theme/icons.dart';
import 'package:kashpay_pos/app/biz/core/theme/typography.dart';
import 'package:go_router/go_router.dart';
import 'package:kashpay_pos/app/biz/core/widgets/primary_button.dart';

/// Generic success page shown at the end of every business payment flow.
/// Mirrors the personal app's general_success_page in spirit.
class PaymentSuccessPage extends StatelessWidget {
  final String title;
  final String subtitle;
  final Map<String, String> details;
  final String reference;

  const PaymentSuccessPage({
    super.key,
    required this.title,
    required this.subtitle,
    required this.details,
    required this.reference,
  });

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _goHome(context);
      },
      child: Scaffold(
        backgroundColor: AppColors.neutralWhite,
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Gap(40.h),
                SvgPicture.asset(
                  AppIcons.successIconPrimary,
                  width: 96.w,
                  height: 96.w,
                ),
                Gap(24.h),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: AppTypography.headingH6Bold.copyWith(
                    color: AppColors.neutralDefault,
                  ),
                ),
                Gap(8.h),
                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: AppTypography.bodySmRegular.copyWith(
                    color: AppColors.neutral400,
                  ),
                ),
                Gap(32.h),
                Container(
                  padding: EdgeInsets.all(16.w),
                  decoration: BoxDecoration(
                    color: AppColors.neutral15,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Column(
                    children: [
                      ...details.entries.map((entry) => Padding(
                            padding: EdgeInsets.only(bottom: 12.h),
                            child: Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  entry.key,
                                  style: AppTypography.bodySmRegular.copyWith(
                                    color: AppColors.neutral500,
                                  ),
                                ),
                                Flexible(
                                  child: Text(
                                    entry.value,
                                    textAlign: TextAlign.end,
                                    style: AppTypography.bodySmMedium.copyWith(
                                      color: AppColors.neutralDefault,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          )),
                      const Divider(),
                      Padding(
                        padding: EdgeInsets.only(top: 8.h),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Reference',
                              style: AppTypography.bodySmRegular.copyWith(
                                color: AppColors.neutral500,
                              ),
                            ),
                            Flexible(
                              child: Text(
                                reference,
                                textAlign: TextAlign.end,
                                style: AppTypography.bodySmMedium.copyWith(
                                  color: AppColors.neutralDefault,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                PrimaryButton(
                  label: 'Done',
                  onPressed: () => _goHome(context),
                ),
                Gap(24.h),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _goHome(BuildContext context) {
    // Reset to the POS home tab (go_router), clearing the payment stack.
    context.go('/');
  }
}
