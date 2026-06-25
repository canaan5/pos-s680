import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:kashpay_pos/app/biz/core/theme/colors.dart';
import 'package:kashpay_pos/app/biz/core/theme/typography.dart';
import 'package:kashpay_pos/app/biz/core/utils/currency_formatter.dart';
import 'package:kashpay_pos/app/biz/features/home/presentation/pages/transaction_details_page.dart';
import 'package:kashpay_pos/app/biz/features/home/presentation/widgets/transaction_avatar.dart';
import 'package:kashpay_pos/app/biz/features/home/presentation/widgets/transaction_models.dart';

/// A single transaction row: logo badge, title + subtitle, signed amount and
/// time. A colored right rail + amount tint surface the success / pending /
/// failed state so it can be read at a glance without opening the receipt.
/// Tapping opens the full [TransactionDetailsPage] (shareable receipt).
/// Shared by the history page groups and the home recent-transactions card.
class TransactionListItem extends StatelessWidget {
  final Transaction transaction;

  /// When false the time-of-day is hidden under the amount — used on the home
  /// card where the rows are already grouped under "today".
  final bool showTime;

  const TransactionListItem({
    super.key,
    required this.transaction,
    this.showTime = true,
  });

  @override
  Widget build(BuildContext context) {
    final isCredit = transaction.isCredit;
    final amountText =
        '${isCredit ? '+' : '-'}₦${CurrencyFormatter.formatNoSymbol(transaction.amount)}';
    final status = transaction.status;
    final statusColor = _statusColor(status);
    final amountColor = status == TxnStatus.success
        ? (isCredit ? AppColors.successDefault : AppColors.neutralDefault)
        : statusColor;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => TransactionDetailsPage(transaction: transaction),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          TransactionAvatar(transaction: transaction),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transaction.title,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w500,
                    height: 20 / 14,
                    letterSpacing: -0.2,
                    color: AppColors.neutralDefault,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (transaction.subtitle.isNotEmpty) ...[
                  SizedBox(height: 2.h),
                  Text(
                    transaction.subtitle,
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w400,
                      height: 16 / 12,
                      color: AppColors.neutral100,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
          SizedBox(width: 8.w),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                amountText,
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  height: 20 / 14,
                  letterSpacing: -0.2,
                  color: amountColor,
                ),
              ),
              if (showTime) ...[
                SizedBox(height: 2.h),
                Text(
                  _shortTime(transaction.date),
                  style: AppTypography.bodyXsRegular.copyWith(
                    color: AppColors.neutral100,
                    fontSize: 10.sp,
                  ),
                ),
              ],
            ],
          ),
          // Status rail: green = successful, amber = pending, red = failed.
          SizedBox(width: 10.w),
          Container(
            width: 3.w,
            height: 36.h,
            decoration: BoxDecoration(
              color: statusColor,
              borderRadius: BorderRadius.circular(2.r),
            ),
          ),
        ],
      ),
    );
  }

  Color _statusColor(TxnStatus status) {
    switch (status) {
      case TxnStatus.failed:
        return AppColors.error500;
      case TxnStatus.pending:
        return AppColors.warningDefault;
      case TxnStatus.success:
        return AppColors.successDefault;
    }
  }

  String _shortTime(DateTime date) {
    final dt = date.toLocal();
    final hour12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final period = dt.hour >= 12 ? 'pm' : 'am';
    return '$hour12:${dt.minute.toString().padLeft(2, '0')}$period';
  }
}
