import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:path_provider/path_provider.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/typography.dart';
import '../../../../core/theme/radius.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/app_page_header.dart';
import '../../data/models/responses/transfer_response.dart';

class TransferReceiptScreen extends StatefulWidget {
  final TransferResponse transfer;

  const TransferReceiptScreen({super.key, required this.transfer});

  @override
  State<TransferReceiptScreen> createState() => _TransferReceiptScreenState();
}

class _TransferReceiptScreenState extends State<TransferReceiptScreen> {
  final ScreenshotController _screenshotController = ScreenshotController();
  bool _isSharing = false;

  Future<void> _shareReceipt() async {
    setState(() {
      _isSharing = true;
    });

    try {
      final image = await _screenshotController.capture();
      if (image == null) return;

      final directory = await getTemporaryDirectory();
      final imagePath = await File(
        '${directory.path}/receipt_${widget.transfer.transactionReference}.png',
      ).create();
      await imagePath.writeAsBytes(image);

      if (!mounted) return;
      await Share.shareXFiles(
        [XFile(imagePath.path)],
        text: 'Transaction Receipt',
      );
    } catch (e) {
      debugPrint('Error sharing receipt: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isSharing = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.neutral100,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.sm.w),
              child: AppPageHeader(
                title: 'Transaction Receipt',
                onBack: () => Navigator.pop(context),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(AppSpacing.md.w),
                child: Screenshot(
                  controller: _screenshotController,
                  child: Container(
                    padding: EdgeInsets.all(AppSpacing.md.w),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.all(AppRadius.md),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min, // Wrap content
                      children: [
                        Text(
                          'Transaction Receipt',
                          style: AppTypography.headingH6Bold.copyWith(
                            color: AppColors.neutralDefault,
                          ),
                        ),
                        Gap(AppSpacing.xs.h),
                        Text(
                          'Cashbridge MFB',
                          style: AppTypography.bodySmRegular.copyWith(
                            color: AppColors.neutral600,
                          ),
                        ),
                        Gap(AppSpacing.lg.h),
                        Divider(color: AppColors.neutral200),
                        Gap(AppSpacing.md.h),

                        _buildReceiptRow(
                          'Amount',
                          '₦${widget.transfer.amount.toStringAsFixed(2)}',
                          isBold: true,
                        ),
                        Gap(AppSpacing.md.h),
                        _buildReceiptRow(
                          'Status',
                          widget.transfer.status.toUpperCase(),
                          color: AppColors.successDefault,
                        ),
                        Gap(AppSpacing.md.h),
                        _buildReceiptRow(
                          'Date',
                          widget.transfer.createdAt,
                        ), // Format date properly
                        Gap(AppSpacing.md.h),
                        _buildReceiptRow(
                          'Sender',
                          'Me',
                        ), // Or actual sender name if available
                        Gap(AppSpacing.md.h),
                        _buildReceiptRow(
                          'Recipient',
                          widget.transfer.recipientName,
                        ),
                        Gap(AppSpacing.md.h),
                        _buildReceiptRow(
                          'Account Number',
                          widget.transfer.recipientAccount,
                        ),
                        Gap(AppSpacing.md.h),
                        _buildReceiptRow(
                          'Reference',
                          widget.transfer.transactionReference,
                        ),

                        Gap(AppSpacing.xl.h),
                        Center(
                          child: Text(
                            'Thank you for banking with us.',
                            style: AppTypography.bodyXsRegular.copyWith(
                              color: AppColors.neutral400,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            PrimaryButton(
              label: _isSharing ? 'Generating...' : 'Share Receipt',
              onPressed: _isSharing ? null : _shareReceipt,
              margin: EdgeInsets.all(AppSpacing.md.w),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReceiptRow(
    String label,
    String value, {
    bool isBold = false,
    Color? color,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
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
            style: isBold
                ? AppTypography.headingH7.copyWith(
                    color: color ?? AppColors.neutralDefault,
                  )
                : AppTypography.bodySmMedium.copyWith(
                    color: color ?? AppColors.neutralDefault,
                  ),
            textAlign: TextAlign.right,
          ),
        ),
      ],
    );
  }
}
