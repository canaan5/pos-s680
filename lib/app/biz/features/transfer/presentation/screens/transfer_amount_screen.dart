import 'package:kashpay_pos/app/biz/core/widgets/app_page_header.dart';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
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
import '../../../../core/utils/bank_icon_helper.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../home/presentation/providers/dashboard_provider.dart';
import '../providers/transfer_provider.dart';
import 'confirm_transaction_sheet.dart';

class TransferAmountScreen extends ConsumerStatefulWidget {
  const TransferAmountScreen({super.key});

  @override
  ConsumerState<TransferAmountScreen> createState() =>
      _TransferAmountScreenState();
}

class _TransferAmountScreenState extends ConsumerState<TransferAmountScreen> {
  String _rawAmount = ''; // digits only, e.g. "2400000" = ₦24,000.00
  final TextEditingController _noteController = TextEditingController();
  bool _hasError = false;
  String? _errorMessage;

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  // Formatted display amount: "₦24,000.00"
  String get _displayAmount {
    if (_rawAmount.isEmpty) return '0.00';
    final cents = int.tryParse(_rawAmount) ?? 0;
    final naira = cents / 100.0;
    return NumberFormat('#,##0.00').format(naira);
  }

  double get _parsedAmount {
    if (_rawAmount.isEmpty) return 0.0;
    final cents = int.tryParse(_rawAmount) ?? 0;
    return cents / 100.0;
  }

  bool get _hasAmount => _parsedAmount > 0;

  void _onKey(String key, {double? balance}) {
    setState(() {
      if (key == 'backspace') {
        if (_rawAmount.isNotEmpty) {
          _rawAmount = _rawAmount.substring(0, _rawAmount.length - 1);
        }
      } else if (key == '.') {
        // Decimal not needed – we use cents-based input
      } else {
        // Limit to 10 digits (max ₦99,999,999.99)
        if (_rawAmount.length < 10) {
          _rawAmount += key;
        }
      }
      // Live validation
      if (balance != null && _parsedAmount > balance) {
        _hasError = true;
        _errorMessage = 'Amount exceeds your available balance';
      } else {
        _hasError = false;
        _errorMessage = null;
      }
    });
  }

  void _onConfirm(double balance) {
    if (!_hasAmount) return;

    if (_parsedAmount > balance) {
      setState(() {
        _hasError = true;
        _errorMessage = 'Amount exceeds your available balance';
      });
      return;
    }

    // T3: Self-transfer guard
    final ownAccount = ref.read(defaultAccountProvider).valueOrNull;
    final recipientAccount = ref.read(transferProvider).accountNumber;
    if (ownAccount != null &&
        recipientAccount != null &&
        ownAccount.accountNumber == recipientAccount) {
      setState(() {
        _hasError = true;
        _errorMessage = 'You cannot transfer to your own account';
      });
      return;
    }

    ref.read(transferProvider.notifier).updateAmount(_parsedAmount);
    ref.read(transferProvider.notifier).updateNote(_noteController.text);

    // Calculate fee then show confirm sheet
    ref
        .read(transferProvider.notifier)
        .calculateFee(
          _parsedAmount,
          ref.read(transferProvider).selectedBankCode ?? '',
        )
        .then((_) {
          if (mounted) {
            showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
              builder: (_) => const ConfirmTransactionSheet(),
            );
          }
        });
  }

  @override
  Widget build(BuildContext context) {
    final transferState = ref.watch(transferProvider);
    final account = transferState.validatedAccount;
    final accountAsync = ref.watch(defaultAccountProvider);

    return Scaffold(
      backgroundColor: AppColors.neutral25,
      body: SafeArea(
        child: Column(
          children: [
            // ── Header ──────────────────────────────────────────────────
            Padding(
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.sm.w),
              child: AppPageHeader(title: 'Send Money to'),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: AppSpacing.sm.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Gap(AppSpacing.sm.h),

                    // ── Recipient Card ───────────────────────────────────
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 12.w,
                        vertical: 12.h,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.all(AppRadius.md),
                      ),
                      child: Row(
                        children: [
                          // Bank logo
                          Builder(
                            builder: (context) {
                              final bankName = account?.bankName ?? '';
                              final localIcon = BankIconHelper.getIconPath(
                                bankName,
                              );
                              return Container(
                                width: 36.w,
                                height: 36.w,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: AppColors.neutral25,
                                ),
                                clipBehavior: Clip.antiAlias,
                                child: localIcon != null
                                    ? Image.asset(localIcon, fit: BoxFit.cover)
                                    : SvgPicture.asset(
                                        AppIcons.bankIcon,
                                        width: 36.w,
                                        height: 36.w,
                                        fit: BoxFit.cover,
                                      ),
                              );
                            },
                          ),
                          Gap(10.w),
                          // Name & account info
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  account?.accountName ?? '',
                                  style: AppTypography.bodyXsMedium.copyWith(
                                    color: AppColors.neutralDefault,
                                  ),
                                ),
                                Gap(2.h),
                                Text(
                                  '${account?.accountNumber ?? ''} • ${account?.bankName ?? ''}',
                                  style: AppTypography.bodyXsRegular.copyWith(
                                    color: AppColors.neutral300,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // Change button
                          GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 10.w,
                                vertical: 3.h,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.neutral50,
                                borderRadius: BorderRadius.all(
                                  AppRadius.circular,
                                ),
                              ),
                              child: Text(
                                'Change',
                                style: AppTypography.bodyXsRegular.copyWith(
                                  color: AppColors.neutralDefault,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    Gap(20.h),

                    // ── Amount Input Card ────────────────────────────────
                    accountAsync.when(
                      data: (defaultAccount) {
                        final balance = defaultAccount?.balanceAsDouble ?? 0.0;
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: _hasError
                                      ? AppColors.error700
                                      : _hasAmount
                                      ? AppColors.success700
                                      : AppColors.primary600,
                                  width: _hasAmount || _hasError ? 1.0 : 1.5,
                                ),
                                borderRadius: BorderRadius.all(AppRadius.sm),
                              ),
                              child: Column(
                                children: [
                                  // Amount display
                                  Container(
                                    width: double.infinity,
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 15.w,
                                      vertical: 18.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _hasAmount
                                          ? AppColors.white
                                          : AppColors.primary600.withValues(
                                              alpha: .03,
                                            ),
                                      borderRadius: BorderRadius.only(
                                        topLeft: AppRadius.sm,
                                        topRight: AppRadius.sm,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          '₦$_displayAmount',
                                          style: AppTypography.clashDisplayH5
                                              .copyWith(
                                                color: _hasAmount
                                                    ? AppColors.neutral800
                                                    : AppColors.neutral300,
                                                fontSize: 24.sp,
                                              ),
                                          textAlign: TextAlign.center,
                                        ),
                                        if (!_hasAmount) ...[
                                          Gap(2.w),
                                          _BlinkingCursor(),
                                        ],
                                      ],
                                    ),
                                  ),
                                  // Balance row
                                  Container(
                                    width: double.infinity,
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 15.w,
                                      vertical: 10.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.neutral25,
                                      borderRadius: BorderRadius.only(
                                        bottomLeft: AppRadius.sm,
                                        bottomRight: AppRadius.sm,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'Account Balance',
                                          style: AppTypography.bodyXsRegular
                                              .copyWith(
                                                color: const Color(0xFF676E76),
                                              ),
                                        ),
                                        Text(
                                          '₦${NumberFormat('#,##0.00').format(balance)}',
                                          style: AppTypography.bodyXsMedium
                                              .copyWith(
                                                color: AppColors.neutralDefault,
                                                fontWeight: FontWeight.w700,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            // Error hint
                            if (_hasError && _errorMessage != null) ...[
                              Gap(4.h),
                              Row(
                                children: [
                                  Icon(
                                    Icons.info_outline,
                                    size: 14.w,
                                    color: AppColors.error700,
                                  ),
                                  Gap(4.w),
                                  Text(
                                    _errorMessage!,
                                    style: AppTypography.bodyXsRegular.copyWith(
                                      color: AppColors.error700,
                                    ),
                                  ),
                                ],
                              ),
                            ],

                            Gap(20.h),

                            // ── Remark Input ─────────────────────────────
                            Container(
                              padding: EdgeInsets.all(12.w),
                              decoration: BoxDecoration(
                                color: AppColors.white,
                                borderRadius: BorderRadius.all(AppRadius.md),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        'Remark',
                                        style: AppTypography.bodyXsRegular
                                            .copyWith(
                                              color: AppColors.neutral800,
                                            ),
                                      ),
                                      Gap(4.w),
                                      Text(
                                        '( Optional )',
                                        style: AppTypography.bodyXsRegular
                                            .copyWith(
                                              color: AppColors.neutral300,
                                              fontStyle: FontStyle.italic,
                                            ),
                                      ),
                                    ],
                                  ),
                                  Gap(4.h),
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 16.w,
                                      vertical: 12.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.neutral25,
                                      borderRadius: BorderRadius.all(
                                        AppRadius.md,
                                      ),
                                    ),
                                    child: TextField(
                                      controller: _noteController,
                                      maxLength: 25,
                                      maxLengthEnforcement:
                                          MaxLengthEnforcement.enforced,
                                      style: AppTypography.bodySmRegular
                                          .copyWith(
                                            color: AppColors.neutralDefault,
                                          ),
                                      decoration: InputDecoration(
                                        isDense: true,
                                        contentPadding: EdgeInsets.zero,
                                        border: InputBorder.none, focusedBorder: InputBorder.none, enabledBorder: InputBorder.none, errorBorder: InputBorder.none, focusedErrorBorder: InputBorder.none, disabledBorder: InputBorder.none,
                                        hintText: 'What are you paying for?',
                                        hintStyle: AppTypography.bodySmRegular
                                            .copyWith(
                                              color: AppColors.textDisabled,
                                            ),
                                        counterStyle: AppTypography
                                            .bodyXsRegular
                                            .copyWith(
                                              color: AppColors.neutral300,
                                            ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            Gap(20.h),

                            // ── Confirm Button ────────────────────────────
                            PrimaryButton(
                              label: 'Confirm',
                              isLoading: transferState.isLoading,
                              onPressed: _hasAmount && !transferState.isLoading
                                  ? () => _onConfirm(balance)
                                  : null,
                            ),
                          ],
                        );
                      },
                      loading: () =>
                          const Center(child: CircularProgressIndicator()),
                      error: (_, __) => const SizedBox.shrink(),
                    ),

                    Gap(20.h),
                  ],
                ),
              ),
            ),

            // ── Numeric Keyboard ─────────────────────────────────────────
            accountAsync.when(
              data: (defaultAccount) {
                final balance = defaultAccount?.balanceAsDouble ?? 0.0;
                return _NumericKeyboard(
                  onKey: (key) => _onKey(key, balance: balance),
                );
              },
              loading: () => _NumericKeyboard(onKey: _onKey),
              error: (_, __) => _NumericKeyboard(onKey: _onKey),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Numeric Keyboard ───────────────────────────────────────────────────────────
class _NumericKeyboard extends StatelessWidget {
  final void Function(String) onKey;

  const _NumericKeyboard({required this.onKey});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFCCCED3),
      padding: EdgeInsets.only(left: 4.w, right: 4.w, top: 6.h, bottom: 20.h),
      child: Column(
        children: [
          _buildRow(['1', '2', '3']),
          Gap(4.h),
          _buildRow(['4', '5', '6']),
          Gap(4.h),
          _buildRow(['7', '8', '9']),
          Gap(4.h),
          _buildRow(['', '0', 'backspace']),
        ],
      ),
    );
  }

  Widget _buildRow(List<String> keys) {
    return Row(
      children: keys.map((key) {
        return Expanded(
          child: GestureDetector(
            onTap: key.isNotEmpty ? () => onKey(key) : null,
            child: Container(
              height: 54.h,
              margin: EdgeInsets.symmetric(horizontal: 2.w),
              decoration: BoxDecoration(
                color: key.isNotEmpty ? AppColors.white : Colors.transparent,
                borderRadius: BorderRadius.all(AppRadius.sm),
              ),
              child: Center(
                child: key == 'backspace'
                    ? Icon(Icons.backspace_outlined, size: 22.w)
                    : Text(
                        key,
                        style: AppTypography.clashDisplayH5.copyWith(
                          fontSize: 22.sp,
                          color: AppColors.neutralDefault,
                        ),
                      ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

// ── Blinking Cursor ─────────────────────────────────────────────────────────────
class _BlinkingCursor extends StatefulWidget {
  @override
  State<_BlinkingCursor> createState() => _BlinkingCursorState();
}

class _BlinkingCursorState extends State<_BlinkingCursor>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _controller,
      child: Container(width: 2.w, height: 24.h, color: AppColors.primary600),
    );
  }
}
