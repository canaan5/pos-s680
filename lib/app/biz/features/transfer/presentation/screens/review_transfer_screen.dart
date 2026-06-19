import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/typography.dart';
import '../../../../core/theme/radius.dart';
import '../../../../core/widgets/app_page_header.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/transaction_pin_dialog.dart';
import '../providers/transfer_provider.dart';
import 'transfer_success_screen.dart';

class ReviewTransferScreen extends ConsumerWidget {
  const ReviewTransferScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transferState = ref.watch(transferProvider);
    final fee = transferState.feeCalculation?.fee ?? 0.0;
    final amount = transferState.amount ?? 0.0;
    final total = amount + fee;

    return Scaffold(
      backgroundColor: AppColors.neutral25,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.sm.w),
              child: AppPageHeader(
                title: 'Review Transfer',
                onBack: () => Navigator.pop(context),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: AppSpacing.sm.w),
                child: Column(
                  children: [
                    GlassCard.white(
                      padding: EdgeInsets.all(AppSpacing.md.w),
                      borderRadius: BorderRadius.all(AppRadius.md),
                      child: Column(
                        children: [
                          Text(
                            'Total Amount',
                            style: AppTypography.bodySmRegular.copyWith(
                              color: AppColors.neutral600,
                            ),
                          ),
                          Gap(4.h),
                          Text(
                            '₦${total.toStringAsFixed(2)}',
                            style: AppTypography.displayMdBold.copyWith(
                              color: AppColors.neutralDefault,
                            ),
                          ),
                          Gap(AppSpacing.lg.h),
                          Divider(color: AppColors.neutral200),
                          Gap(AppSpacing.md.h),

                          _buildDetailRow(
                            'Recipient',
                            transferState.validatedAccount?.accountName ??
                                'N/A',
                          ),
                          Gap(12.h),
                          _buildDetailRow(
                            'Bank',
                            transferState.validatedAccount?.bankName ?? 'N/A',
                          ),
                          Gap(12.h),
                          _buildDetailRow(
                            'Account Number',
                            transferState.validatedAccount?.accountNumber ??
                                'N/A',
                          ),
                          Gap(12.h),
                          _buildDetailRow(
                            'Narration',
                            transferState.note?.isNotEmpty == true
                                ? transferState.note!
                                : 'None',
                          ),

                          Gap(AppSpacing.md.h),
                          Container(
                            padding: EdgeInsets.all(12.w),
                            decoration: BoxDecoration(
                              color: AppColors.neutral25,
                              borderRadius: BorderRadius.all(AppRadius.sm),
                            ),
                            child: Column(
                              children: [
                                _buildDetailRow(
                                  'Amount',
                                  '₦${amount.toStringAsFixed(2)}',
                                ),
                                Gap(8.h),
                                _buildDetailRow(
                                  'Fee',
                                  '₦${fee.toStringAsFixed(2)}',
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Spacer(), // Push button to bottom
            const Spacer(),
            PrimaryButton(
              label: 'Confirm Transfer',
              onPressed: () async {
                final pin = await TransactionPinDialog.show(context: context);
                if (pin == null || !context.mounted) return;

                final success = await ref
                    .read(transferProvider.notifier)
                    .processTransfer(
                      sourceAccountId: "DEFAULT_ACCOUNT",
                      destinationAccountNumber:
                          transferState.validatedAccount?.accountNumber ?? '',
                      destinationBankCode: transferState.selectedBankCode ?? '',
                      amount: transferState.amount ?? 0,
                      transactionPin: pin,
                      note: transferState.note,
                    );

                if (!context.mounted) return;
                if (success) {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const TransferSuccessScreen(),
                    ),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        ref.read(transferProvider).error ?? 'Transfer failed',
                      ),
                    ),
                  );
                }
              },
              isLoading: transferState.isLoading,
              margin: EdgeInsets.all(AppSpacing.sm.w),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppTypography.bodySmRegular.copyWith(
            color: AppColors.neutral600,
          ),
        ),
        Gap(16.w),
        Flexible(
          child: Text(
            value,
            style: AppTypography.bodySmBold.copyWith(
              color: AppColors.neutralDefault,
            ),
            textAlign: TextAlign.right,
          ),
        ),
      ],
    );
  }
}
