import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import '../theme/colors.dart';
import '../theme/typography.dart';

class AppLoadingDialog extends StatelessWidget {
  const AppLoadingDialog({super.key});

  static void show(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const AppLoadingDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 24.h, horizontal: 24.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(
                AppColors.primaryDefault,
              ),
            ),
            Gap(16.h),
            Text(
              'Processing...',
              style: AppTypography.bodyMdMedium.copyWith(
                color: AppColors.neutralDefault,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
