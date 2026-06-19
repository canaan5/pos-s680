import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/theme/typography.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../data/models/responses/validate_smart_card_response.dart';

class CableTVValidationSheet extends StatelessWidget {
  final ValidateSmartCardResponse validationResponse;
  final VoidCallback onConfirm;

  const CableTVValidationSheet({
    super.key,
    required this.validationResponse,
    required this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 40.h),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 48.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: AppColors.neutral200,
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
          ),
          Gap(24.h),
          Text(
            'Confirm Details',
            style: AppTypography.headingH6Bold.copyWith(
              color: AppColors.neutralDefault,
            ),
            textAlign: TextAlign.center,
          ),
          Gap(8.h),
          Text(
            'Please verify the details below before proceeding.',
            style: AppTypography.bodySmRegular.copyWith(
              color: AppColors.neutral500,
            ),
            textAlign: TextAlign.center,
          ),
          Gap(24.h),
          _buildDetailRow('Account Name', validationResponse.customerName),
          if (validationResponse.currentPackage != null) ...[
            Gap(16.h),
            _buildDetailRow(
              'Current Package',
              validationResponse.currentPackage!.name,
            ),
            if (validationResponse.currentPackage!.code.isNotEmpty) ...[
              Gap(4.h),
              Text(
                '(${validationResponse.currentPackage!.code})',
                style: AppTypography.bodyXsRegular.copyWith(
                  color: AppColors.neutral400,
                ),
                textAlign: TextAlign.right,
              ),
            ],
          ],

          Gap(32.h),
          PrimaryButton(
            label: 'Confirm & Continue',
            onPressed: () {
              Navigator.pop(context);
              onConfirm();
            },
          ),
          Gap(16.h),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: AppTypography.bodyMdMedium.copyWith(
                color: AppColors.error600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppTypography.bodySmRegular.copyWith(
            color: AppColors.neutral500,
          ),
        ),
        Flexible(
          child: Text(
            value,
            style: AppTypography.bodySmMedium.copyWith(
              color: AppColors.neutralDefault,
            ),
            textAlign: TextAlign.right,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
