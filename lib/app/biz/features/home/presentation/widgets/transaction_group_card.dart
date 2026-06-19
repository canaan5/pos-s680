import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:kashpay_pos/app/biz/core/theme/colors.dart';
import 'package:kashpay_pos/app/biz/core/theme/typography.dart';
import 'package:kashpay_pos/app/biz/features/home/presentation/widgets/transaction_list_item.dart';
import 'package:kashpay_pos/app/biz/features/home/presentation/widgets/transaction_models.dart';

/// A dated group of transactions ("Today", "Yesterday", "12 June 2026") shown
/// as a white card with divider-separated [TransactionListItem]s.
class TransactionGroupCard extends StatelessWidget {
  final TransactionGroup group;

  const TransactionGroupCard({super.key, required this.group});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(bottom: 12.h, left: 4.w),
          child: Text(
            group.dateLabel,
            style: AppTypography.bodyXsRegular.copyWith(
              color: AppColors.neutral400,
            ),
          ),
        ),
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(16.r),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: ListView.separated(
            physics: const NeverScrollableScrollPhysics(),
            shrinkWrap: true,
            padding: EdgeInsets.zero,
            itemCount: group.transactions.length,
            separatorBuilder: (context, index) => Padding(
              padding: EdgeInsets.symmetric(vertical: 16.h),
              child: Divider(
                height: 1.h,
                thickness: 1,
                color: AppColors.neutral25,
              ),
            ),
            itemBuilder: (context, index) =>
                TransactionListItem(transaction: group.transactions[index]),
          ),
        ),
      ],
    );
  }
}
