import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../../core/theme/colors.dart';
import '../../../../core/theme/radius.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/typography.dart';

/// CBN bank code for Cashbridge MFB. A "Same Bank" transfer stays inside
/// Cashbridge; "Other Banks" goes out over NIP. Kept here so the transfer
/// chooser and the bank-list filter share one source of truth.
const String kCashbridgeBankCode = '090634';

/// The two destinations the user picks between before a transfer begins.
enum TransferType { sameBank, otherBanks }

/// Ask the agent whether they're sending to Cashbridge (Same Bank) or another
/// bank, before entering the transfer flow. Returns the chosen [TransferType],
/// or null if dismissed.
Future<TransferType?> showTransferTypeSheet(BuildContext context) {
  return showModalBottomSheet<TransferType>(
    context: context,
    backgroundColor: AppColors.neutralWhite,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: AppRadius.lg),
    ),
    builder: (context) => const _TransferTypeSheet(),
  );
}

class _TransferTypeSheet extends StatelessWidget {
  const _TransferTypeSheet();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.md.w,
          AppSpacing.md.h,
          AppSpacing.md.w,
          AppSpacing.lg.h,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40.w,
                height: 4.h,
                decoration: const BoxDecoration(
                  color: AppColors.neutral200,
                  borderRadius: BorderRadius.all(AppRadius.circular),
                ),
              ),
            ),
            Gap(AppSpacing.md.h),
            Text('Send money to', style: AppTypography.headingH5Bold),
            Gap(AppSpacing.xs.h),
            Text(
              'Choose where you want to send money.',
              style: AppTypography.bodySmRegular
                  .copyWith(color: AppColors.neutral500),
            ),
            Gap(AppSpacing.lg.h),
            _OptionTile(
              icon: Icons.account_balance_wallet_outlined,
              title: 'Same Bank (Cashbridge)',
              subtitle: 'Send to a Cashbridge account or username — instant.',
              onTap: () => Navigator.pop(context, TransferType.sameBank),
            ),
            Gap(AppSpacing.sm.h),
            _OptionTile(
              icon: Icons.account_balance_outlined,
              title: 'Other Banks',
              subtitle: 'Send to any other Nigerian bank account.',
              onTap: () => Navigator.pop(context, TransferType.otherBanks),
            ),
          ],
        ),
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: const BorderRadius.all(AppRadius.md),
      child: Container(
        padding: EdgeInsets.all(AppSpacing.md.w),
        decoration: BoxDecoration(
          color: AppColors.neutral25,
          borderRadius: const BorderRadius.all(AppRadius.md),
          border: Border.all(color: AppColors.neutral100),
        ),
        child: Row(
          children: [
            Container(
              width: 44.w,
              height: 44.w,
              decoration: const BoxDecoration(
                color: AppColors.primary50,
                borderRadius: BorderRadius.all(AppRadius.sm),
              ),
              child: Icon(icon, color: AppColors.primaryDefault, size: 22.w),
            ),
            Gap(AppSpacing.md.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTypography.bodyMdBold),
                  Gap(2.h),
                  Text(
                    subtitle,
                    style: AppTypography.bodySmRegular
                        .copyWith(color: AppColors.neutral500),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: AppColors.neutral400, size: 20.w),
          ],
        ),
      ),
    );
  }
}
