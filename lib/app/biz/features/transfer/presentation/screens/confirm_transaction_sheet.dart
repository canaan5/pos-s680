import 'package:flutter/material.dart';
import 'package:kashpay_pos/app/biz/core/network/dio_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gap/gap.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/colors.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/typography.dart';
import '../../../../core/theme/radius.dart';
import '../../../../core/theme/icons.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/utils/bank_icon_helper.dart';
import '../../../home/presentation/providers/dashboard_provider.dart';
import '../providers/transfer_provider.dart';
import '../../../../core/widgets/transaction_pin_dialog.dart';
import '../../../../core/widgets/app_loading_dialog.dart';
import 'transfer_success_screen.dart';

class ConfirmTransactionSheet extends ConsumerWidget {
  const ConfirmTransactionSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transferState = ref.watch(transferProvider);
    final account = transferState.validatedAccount;
    final amount = transferState.amount ?? 0.0;
    final fee = transferState.feeCalculation?.fee ?? 10.0;
    final bankName = account?.bankName ?? '';
    final defaultAccount = ref.watch(defaultAccountProvider).valueOrNull;

    final fmt = NumberFormat('#,##0');

    return Container(
      decoration: BoxDecoration(
        color: AppColors.neutral25,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Drag handle ──────────────────────────────────────────────
          Padding(
            padding: EdgeInsets.symmetric(vertical: 8.h),
            child: Center(
              child: Container(
                width: 37.w,
                height: 5.h,
                decoration: BoxDecoration(
                  color: AppColors.neutral300,
                  borderRadius: BorderRadius.all(AppRadius.circular),
                ),
              ),
            ),
          ),

          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.sm.w,
              vertical: 8.h,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Header ──────────────────────────────────────────────
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: SvgPicture.asset(
                    AppIcons.arrowLeft,
                    width: 20.w,
                    height: 20.w,
                    colorFilter: ColorFilter.mode(
                      AppColors.neutralDefault,
                      BlendMode.srcIn,
                    ),
                  ),
                ),

                Gap(AppSpacing.sm.h),

                Text(
                  'Confirm Transaction',
                  style: AppTypography.headingH7.copyWith(
                    color: AppColors.neutralDefault,
                  ),
                ),

                Gap(20.h),

                // ── Amount Card ──────────────────────────────────────────
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(16.w),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.all(AppRadius.sm),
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
                      Text(
                        '₦${fmt.format(amount)}',
                        style: AppTypography.clashDisplayH5.copyWith(
                          color: AppColors.neutralDefault,
                          fontSize: 28.sp,
                        ),
                      ),
                      Gap(8.h),
                      // Fee badge
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 12.w,
                          vertical: 4.h,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary50,
                          borderRadius: BorderRadius.all(AppRadius.circular),
                        ),
                        child: Text(
                          'Transfer fee  -  ₦${fmt.format(fee)}',
                          style: AppTypography.bodyXsMedium.copyWith(
                            color: AppColors.primaryDefault,
                            fontSize: 8.sp,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                Gap(20.h),

                // ── Recipient Details Card ───────────────────────────────
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(16.w),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.all(AppRadius.sm),
                  ),
                  child: Column(
                    children: [
                      // Sender row (CashbridgePay account)
                      Row(
                        children: [
                          // CashbridgePay app icon
                          Container(
                            width: 40.w,
                            height: 40.w,
                            decoration: BoxDecoration(
                              color: AppColors.primaryDefault.withValues(
                                alpha: 0.2,
                              ),
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: ClipOval(
                                child: Container(
                                  width: 30.w,
                                  height: 30.w,
                                  color: AppColors.primaryDefault,
                                  child: Center(
                                    child: Image.asset(
                                      'assets/images/app-icon.png',
                                      width: 20.w,
                                      height: 20.w,
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Gap(12.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  defaultAccount?.accountName ?? 'You',
                                  style: AppTypography.bodySmMedium.copyWith(
                                    color: AppColors.neutral700,
                                  ),
                                ),
                                Text(
                                  defaultAccount?.accountNumber ??
                                      'Cashbridge Pay Account',
                                  style: AppTypography.bodySmRegular.copyWith(
                                    color: AppColors.neutral300,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      // Arrow connector
                      Container(
                        padding: EdgeInsets.symmetric(vertical: 8.h),
                        margin: EdgeInsets.only(
                          left: 12.w,
                          top: 3.h,
                          bottom: 3.h,
                        ),
                        child: Row(
                          children: [
                            SvgPicture.asset(
                              AppIcons.doubleArrowDown,
                              width: 12.w,
                              height: 15.w,
                              colorFilter: ColorFilter.mode(
                                AppColors.neutral300,
                                BlendMode.srcIn,
                              ),
                            ),
                            Gap(8.w),
                            Expanded(
                              child: Divider(
                                color: const Color(0xFFF7F7F8),
                                height: 1,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Recipient row
                      Row(
                        children: [
                          // Recipient bank icon
                          _buildBankAvatar(bankName),
                          Gap(12.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  account?.accountName ?? '',
                                  style: AppTypography.bodySmMedium.copyWith(
                                    color: AppColors.neutral700,
                                  ),
                                ),
                                Text(
                                  account?.accountNumber ?? '',
                                  style: AppTypography.bodySmRegular.copyWith(
                                    color: AppColors.neutral300,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                Gap(20.h),

                // ── Confirm Payment Button ───────────────────────────────
                PrimaryButton(
                  label: 'Confirm Payment',
                  onPressed: () async {
                    // Show PIN dialog on top of this sheet
                    final pin = await TransactionPinDialog.show(
                      context: context,
                    );
                    if (pin == null || !context.mounted) return;

                    // Validate required state before proceeding
                    final ts = ref.read(transferProvider);
                    if (ts.validatedAccount == null ||
                        ts.selectedBankCode == null ||
                        ts.amount == null) {
                      if (!context.mounted) return;
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Missing transfer details. Please go back and try again.',
                          ),
                        ),
                      );
                      return;
                    }

                    try {
                      // Show loading indicator
                      AppLoadingDialog.show(context);

                      // Process transfer
                      final defaultAccount = await ref.read(
                        defaultAccountProvider.future,
                      );
                      if (defaultAccount == null) {
                        if (context.mounted) {
                          Navigator.pop(context); // dismiss loading
                        }
                        return;
                      }

                      final success = await ref
                          .read(transferProvider.notifier)
                          .processTransfer(
                            sourceAccountId: defaultAccount.id,
                            destinationAccountNumber:
                                ts.validatedAccount!.accountNumber,
                            destinationBankCode: ts.selectedBankCode!,
                            amount: ts.amount!,
                            transactionPin: pin,
                            note: ts.note,
                          );

                      // Use global navigator key for reliable navigation
                      // from within the bottom sheet after async operations
                      final navigator = navigatorKey.currentState;
                      if (navigator == null) return;

                      // Dismiss loading dialog
                      navigator.pop();

                      if (success) {
                        // Navigate to success, clearing the entire stack
                        navigator.pushAndRemoveUntil(
                          MaterialPageRoute(
                            builder: (_) => const TransferSuccessScreen(),
                          ),
                          (route) => false,
                        );
                      } else {
                        // Pop confirm sheet, show error
                        navigator.pop();
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                ref.read(transferProvider).error ??
                                    'Transfer failed. Try again.',
                              ),
                            ),
                          );
                        }
                      }
                    } catch (e) {
                      final navigator = navigatorKey.currentState;
                      // Dismiss loading if still showing
                      navigator?.pop();
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Transfer error: $e')),
                        );
                      }
                    }
                  },
                ),

                Gap(AppSpacing.sm.h),
              ],
            ),
          ),

          // ── Bottom safe area ─────────────────────────────────────────
          SizedBox(height: MediaQuery.of(context).padding.bottom),
        ],
      ),
    );
  }

  Widget _buildBankAvatar(String bankCode) {
    final localIcon = BankIconHelper.getIconPath(bankCode);
    if (localIcon != null) {
      return Container(
        width: 40.w,
        height: 40.w,
        decoration: BoxDecoration(
          color: Colors.transparent,
          shape: BoxShape.circle,
        ),
        child: ClipOval(
          child: Image.asset(
            localIcon,
            width: 40.w,
            height: 40.w,
            fit: BoxFit.cover,
          ),
        ),
      );
    }

    // Fallback: generic bank icon
    return Container(
      width: 40.w,
      height: 40.w,
      decoration: BoxDecoration(
        color: AppColors.primary100.withValues(alpha: 0.3),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: SvgPicture.asset(AppIcons.bankIcon, width: 40.w, height: 40.w),
      ),
    );
  }
}
