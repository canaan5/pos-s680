import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
import '../providers/transfer_provider.dart';
import 'review_transfer_screen.dart';

class AmountEntryScreen extends ConsumerStatefulWidget {
  const AmountEntryScreen({super.key});

  @override
  ConsumerState<AmountEntryScreen> createState() => _AmountEntryScreenState();
}

class _AmountEntryScreenState extends ConsumerState<AmountEntryScreen> {
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  double? _enteredAmount;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    // Pre-fill if state has it (e.g. back navigation)
    final state = ref.read(transferProvider);
    if (state.amount != null) {
      _amountController.text = state.amount!.toStringAsFixed(2);
      _enteredAmount = state.amount;
    }
    if (state.note != null) {
      _noteController.text = state.note!;
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _onAmountChanged(String value) {
    if (value.isEmpty) {
      setState(() {
        _enteredAmount = null;
        _errorText = null;
      });
      return;
    }

    try {
      final amount = double.parse(value.replaceAll(',', ''));
      setState(() {
        _enteredAmount = amount;
        _errorText = null;
      });

      // Auto-calculate fee
      final state = ref.read(transferProvider);
      if (state.validatedAccount != null) {
        ref
            .read(transferProvider.notifier)
            .calculateFee(amount, state.selectedBankCode!);
      }
    } catch (e) {
      setState(() {
        _errorText = 'Invalid amount';
      });
    }
  }

  void _onContinue() {
    if (_enteredAmount == null || _enteredAmount! <= 0) {
      setState(() {
        _errorText = 'Please enter a valid amount';
      });
      return;
    }

    ref.read(transferProvider.notifier).updateAmount(_enteredAmount!);
    ref.read(transferProvider.notifier).updateNote(_noteController.text);

    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ReviewTransferScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final transferState = ref.watch(transferProvider);

    return Scaffold(
      backgroundColor: AppColors.neutral25,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.sm.w),
              child: AppPageHeader(
                title: 'Transfer Amount',
                onBack: () => Navigator.pop(context),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: AppSpacing.sm.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Recipient Info Card (Condensed)
                    if (transferState.validatedAccount != null)
                      GlassCard.glass(
                        padding: EdgeInsets.all(AppSpacing.sm.w),
                        borderRadius: BorderRadius.all(AppRadius.md),
                        opacity: 0.1,
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 20.r,
                              backgroundColor: AppColors.primary50,
                              child: Text(
                                transferState.validatedAccount!.accountName[0]
                                    .toUpperCase(),
                                style: AppTypography.bodyMdBold.copyWith(
                                  color: AppColors.primaryDefault,
                                ),
                              ),
                            ),
                            Gap(AppSpacing.sm.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    transferState.validatedAccount!.accountName,
                                    style: AppTypography.bodyMdBold.copyWith(
                                      color: AppColors.neutralDefault,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    '${transferState.validatedAccount!.bankName} • ${transferState.validatedAccount!.accountNumber}',
                                    style: AppTypography.bodyXsRegular.copyWith(
                                      color: AppColors.neutral600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    Gap(AppSpacing.md.h),

                    // Amount Input Card
                    GlassCard.white(
                      padding: EdgeInsets.all(AppSpacing.md.w),
                      borderRadius: BorderRadius.all(AppRadius.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'How much do you want to send?',
                            style: AppTypography.bodySmRegular.copyWith(
                              color: AppColors.neutral600,
                            ),
                          ),
                          Gap(AppSpacing.sm.h),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Text(
                                '₦',
                                style: AppTypography.displaySmBold.copyWith(
                                  color: AppColors.neutralDefault,
                                  fontSize: 32.sp,
                                ),
                              ),
                              Gap(AppSpacing.xxs.w),
                              Expanded(
                                child: TextField(
                                  controller: _amountController,
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                  inputFormatters: [
                                    FilteringTextInputFormatter.allow(
                                      RegExp(r'^\d+\.?\d{0,2}'),
                                    ),
                                  ],
                                  style: AppTypography.displaySmBold.copyWith(
                                    fontSize: 32.sp,
                                    color: AppColors.neutralDefault,
                                  ),
                                  decoration: InputDecoration(
                                    hintText: '0.00',
                                    hintStyle: AppTypography.displaySmBold
                                        .copyWith(
                                          fontSize: 32.sp,
                                          color: AppColors.textDisabled,
                                        ),
                                    border: InputBorder.none, focusedBorder: InputBorder.none, enabledBorder: InputBorder.none, errorBorder: InputBorder.none, focusedErrorBorder: InputBorder.none, disabledBorder: InputBorder.none,
                                  ),
                                  onChanged: _onAmountChanged,
                                ),
                              ),
                            ],
                          ),
                          if (_errorText != null) ...[
                            Gap(AppSpacing.xxs.h),
                            Text(
                              _errorText!,
                              style: AppTypography.bodySmRegular.copyWith(
                                color: AppColors.error700,
                              ),
                            ),
                          ],
                          if (transferState.feeCalculation != null) ...[
                            Gap(AppSpacing.md.h),
                            Container(
                              padding: EdgeInsets.all(12.w),
                              decoration: BoxDecoration(
                                color: AppColors.neutral25,
                                borderRadius: BorderRadius.all(AppRadius.sm),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Fee:',
                                    style: AppTypography.bodySmRegular.copyWith(
                                      color: AppColors.neutral600,
                                    ),
                                  ),
                                  Text(
                                    '₦${transferState.feeCalculation!.fee.toStringAsFixed(2)}',
                                    style: AppTypography.bodySmBold.copyWith(
                                      color: AppColors.neutralDefault,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    Gap(AppSpacing.md.h),

                    // Note Input Card
                    GlassCard.white(
                      padding: EdgeInsets.all(AppSpacing.sm.w),
                      borderRadius: BorderRadius.all(AppRadius.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Narration (Optional)',
                            style: AppTypography.bodySmRegular.copyWith(
                              color: AppColors.neutral600,
                            ),
                          ),
                          Gap(AppSpacing.xs.h),
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 12.w),
                            decoration: BoxDecoration(
                              color: AppColors.neutral25,
                              borderRadius: BorderRadius.all(AppRadius.sm),
                            ),
                            child: TextField(
                              controller: _noteController,
                              maxLines: 3,
                              maxLength: 100,
                              style: AppTypography.bodyMdRegular.copyWith(
                                color: AppColors.neutralDefault,
                              ),
                              decoration: InputDecoration(
                                hintText: 'Add a note to this transfer',
                                hintStyle: AppTypography.bodyMdRegular.copyWith(
                                  color: AppColors.textDisabled,
                                ),
                                border: InputBorder.none, focusedBorder: InputBorder.none, enabledBorder: InputBorder.none, errorBorder: InputBorder.none, focusedErrorBorder: InputBorder.none, disabledBorder: InputBorder.none,
                                counterText:
                                    "", // Hide character count or implement properly
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Continue Button
            PrimaryButton(
              label: 'Review Transfer',
              onPressed: _enteredAmount != null && _enteredAmount! > 0
                  ? _onContinue
                  : null,
              isLoading: transferState.isLoading,
              margin: EdgeInsets.all(AppSpacing.sm.w),
            ),
          ],
        ),
      ),
    );
  }
}
