import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gap/gap.dart';
import '../models/timeline_event.dart';
import '../theme/colors.dart';
import '../theme/icons.dart';
import '../theme/typography.dart';
import 'primary_button.dart';
import 'transaction_timeline.dart';

import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

class GeneralSuccessPage extends StatefulWidget {
  final String title;
  final String description;
  final double amount;
  final String recipient;
  final String? recipientLabel;
  final String? token; // Added token
  final VoidCallback? onShare;
  final VoidCallback? onPrint;
  final VoidCallback onDone;
  final bool showBeneficiarySave;
  final ValueChanged<bool>? onBeneficiarySave;
  final List<TimelineEvent>? timeline;

  const GeneralSuccessPage({
    super.key,
    required this.title,
    required this.description,
    required this.amount,
    required this.recipient,
    this.recipientLabel = 'You have successfully sent money to',
    this.token, // Added token
    this.onShare,
    this.onPrint,
    required this.onDone,
    this.showBeneficiarySave = false,
    this.onBeneficiarySave,
    this.timeline,
  });

  @override
  State<GeneralSuccessPage> createState() => _GeneralSuccessPageState();
}

class _GeneralSuccessPageState extends State<GeneralSuccessPage> {
  bool _saveBeneficiary = false;

  void _copyToken() {
    if (widget.token != null) {
      Clipboard.setData(ClipboardData(text: widget.token!));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Token copied to clipboard'),
          backgroundColor: AppColors.successDefault,
        ),
      );
    }
  }

  String get _formattedAmount {
    final formatter = NumberFormat("#,##0", "en_US");
    return formatter.format(widget.amount);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.w),
            child: Column(
              children: [
                Gap(80.h),
                Center(child: SvgPicture.asset(AppIcons.successBadge)),
                Gap(24.h),
                Text(
                  widget.title,
                  textAlign: TextAlign.center,
                  style: AppTypography.clashDisplayH6.copyWith(
                    color: AppColors.neutralDefault,
                    letterSpacing: 0,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Gap(8.h),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: widget.amount <= 0.0
                      ? Text(
                          widget.description,
                          textAlign: TextAlign.center,
                          style: AppTypography.bodySmRegular.copyWith(
                            color: AppColors.neutral800,
                          ),
                        )
                      : RichText(
                          textAlign: TextAlign.center,
                          text: TextSpan(
                            style: AppTypography.bodySmRegular.copyWith(
                              color: AppColors.neutral800,
                            ),
                            children: [
                              TextSpan(text: '${widget.recipientLabel} '),
                              if (widget.token != null) ...[
                                TextSpan(
                                  text: '₦$_formattedAmount',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const TextSpan(text: ' to Meter '),
                                TextSpan(
                                  text: widget.recipient,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const TextSpan(
                                  text: '. Copy your token below.',
                                ),
                              ] else ...[
                                TextSpan(
                                  text: '₦$_formattedAmount',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const TextSpan(text: ' to '),
                                TextSpan(
                                  text: '${widget.recipient}.',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const TextSpan(
                                  text: ' The funds are on the way.',
                                ),
                              ],
                            ],
                          ),
                        ),
                ),
                if (widget.timeline != null && widget.timeline!.isNotEmpty) ...[
                  Gap(32.h),
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(16.w),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF9FAFB),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: TransactionTimeline(events: widget.timeline!),
                  ),
                ],
                if (widget.token != null) ...[
                  Gap(24.h),
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(
                        color: AppColors.successDefault,
                        width: 2.w,
                      ),
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.symmetric(vertical: 10.h),
                          decoration: BoxDecoration(
                            color: AppColors.successDefault,
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(9.r),
                            ),
                          ),
                          child: Text(
                            'TOKEN NUMBER',
                            textAlign: TextAlign.center,
                            style: AppTypography.bodyXsMedium.copyWith(
                              color: AppColors.white,
                              letterSpacing: 1.2,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Container(
                          padding: EdgeInsets.symmetric(
                            vertical: 20.h,
                            horizontal: 16.w,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.vertical(
                              bottom: Radius.circular(10.r),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                widget.token!,
                                style: AppTypography.bodySmMedium.copyWith(
                                  color: AppColors.neutralDefault,
                                ),
                              ),
                              GestureDetector(
                                onTap: _copyToken,
                                child: Row(
                                  children: [
                                    SvgPicture.asset(
                                      AppIcons.copy,
                                      width: 20.w,
                                      colorFilter: const ColorFilter.mode(
                                        AppColors.neutral600,
                                        BlendMode.srcIn,
                                      ),
                                    ),
                                    Gap(4.w),
                                    Text(
                                      'Copy',
                                      style: AppTypography.bodySmMedium
                                          .copyWith(
                                            color: AppColors.neutral600,
                                          ),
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
                ],
                Gap(40.h),
                if (widget.showBeneficiarySave) ...[
                  Container(
                    padding: EdgeInsets.symmetric(vertical: 16.h),
                    decoration: BoxDecoration(
                      border: Border(
                        top: BorderSide(color: AppColors.neutral50, width: 1.w),
                        bottom: BorderSide(
                          color: AppColors.neutral25,
                          width: 1.w,
                        ),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Save beneficiary for future actions?',
                          style: AppTypography.bodySmMedium.copyWith(
                            color: AppColors.neutral800,
                          ),
                        ),
                        Switch.adaptive(
                          value: _saveBeneficiary,
                          onChanged: (value) {
                            setState(() {
                              _saveBeneficiary = value;
                            });
                            widget.onBeneficiarySave?.call(value);
                          },
                          activeTrackColor: AppColors.accentDefault,
                          activeColor: AppColors.white,
                        ),
                      ],
                    ),
                  ),
                  Gap(24.h),
                ],
                Column(
                  children: [
                    PrimaryButton(
                      label: 'Done',
                      onPressed: widget.onDone,
                      backgroundColor: AppColors.successDefault,
                      textColor: AppColors.white,
                    ),
                    if (widget.onPrint != null) ...[
                      Gap(16.h),
                      SizedBox(
                        width: double.infinity,
                        child: TextButton.icon(
                          onPressed: widget.onPrint,
                          icon: const Icon(Icons.print_outlined,
                              color: AppColors.success900, size: 20),
                          label: Text(
                            'Print Receipt',
                            style: AppTypography.bodyMdMedium.copyWith(
                              color: AppColors.success900,
                            ),
                          ),
                          style: TextButton.styleFrom(
                            backgroundColor: AppColors.success50,
                            padding: EdgeInsets.symmetric(vertical: 16.h),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(32.r),
                              side: const BorderSide(color: AppColors.white),
                            ),
                          ),
                        ),
                      ),
                    ],
                    if (widget.onShare != null) ...[
                      Gap(16.h),
                      SizedBox(
                        width: double.infinity,
                        child: TextButton(
                          onPressed: widget.onShare,
                          style: TextButton.styleFrom(
                            backgroundColor: AppColors.success50,
                            padding: EdgeInsets.symmetric(vertical: 16.h),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(32.r),
                              side: const BorderSide(color: AppColors.white),
                            ),
                          ),
                          child: Text(
                            'Share Receipt',
                            style: AppTypography.bodyMdMedium.copyWith(
                              color: AppColors.success900,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                Gap(24.h),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
