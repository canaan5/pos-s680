import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

import 'package:kashpay_pos/app/biz/core/theme/colors.dart';
import 'package:kashpay_pos/app/biz/core/theme/typography.dart';
import 'package:kashpay_pos/app/biz/features/home/presentation/providers/transaction_history_provider.dart';

/// Filter sheet for the transaction history page. Lets the merchant narrow the
/// loaded rows by transaction type, status, and a date range. Selections are
/// staged locally and only pushed to [transactionHistoryProvider] on "Apply",
/// so dismissing the sheet leaves the list untouched.
class TransactionFilterBottomSheet extends ConsumerStatefulWidget {
  const TransactionFilterBottomSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const TransactionFilterBottomSheet(),
    );
  }

  @override
  ConsumerState<TransactionFilterBottomSheet> createState() =>
      _TransactionFilterBottomSheetState();
}

class _TransactionFilterBottomSheetState
    extends ConsumerState<TransactionFilterBottomSheet> {
  late Set<String> _types;
  late Set<String> _statuses;
  DateTime? _startDate;
  DateTime? _endDate;

  @override
  void initState() {
    super.initState();
    final state = ref.read(transactionHistoryProvider).valueOrNull;
    _types = {...?state?.selectedTypes};
    _statuses = {...?state?.selectedStatuses};
    _startDate = state?.startDate;
    _endDate = state?.endDate;
  }

  Future<void> _pickDate({required bool isStart}) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: (isStart ? _startDate : _endDate) ?? now,
      firstDate: DateTime(now.year - 5),
      lastDate: now,
    );
    if (picked == null) return;
    setState(() {
      if (isStart) {
        _startDate = picked;
      } else {
        _endDate = picked;
      }
    });
  }

  void _apply() {
    final notifier = ref.read(transactionHistoryProvider.notifier);
    notifier.setTypes(_types.toList());
    notifier.setStatuses(_statuses.toList());
    notifier.setDateRange(start: _startDate, end: _endDate);
    Navigator.of(context).pop();
  }

  void _reset() {
    setState(() {
      _types = {};
      _statuses = {};
      _startDate = null;
      _endDate = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.neutral25,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 24.h),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: AppColors.neutral100,
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),
            ),
            SizedBox(height: 16.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Filter Transactions',
                  style: AppTypography.bodyLgBold.copyWith(
                    color: AppColors.neutralDefault,
                  ),
                ),
                GestureDetector(
                  onTap: _reset,
                  child: Text(
                    'Reset',
                    style: AppTypography.bodySmMedium.copyWith(
                      color: AppColors.primaryDefault,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 20.h),
            _sectionLabel('Type'),
            SizedBox(height: 10.h),
            Wrap(
              spacing: 8.w,
              runSpacing: 8.h,
              children: [
                for (final type in TransactionFilterTypes.all)
                  _chip(
                    label: type,
                    selected: _types.contains(type),
                    onTap: () => setState(() {
                      if (_types.contains(type)) {
                        _types.remove(type);
                      } else {
                        _types.add(type);
                      }
                    }),
                  ),
              ],
            ),
            SizedBox(height: 20.h),
            _sectionLabel('Status'),
            SizedBox(height: 10.h),
            Wrap(
              spacing: 8.w,
              runSpacing: 8.h,
              children: [
                for (final status in TransactionFilterTypes.statuses)
                  _chip(
                    label: status,
                    selected: _statuses.contains(status),
                    onTap: () => setState(() {
                      if (_statuses.contains(status)) {
                        _statuses.remove(status);
                      } else {
                        _statuses.add(status);
                      }
                    }),
                  ),
              ],
            ),
            SizedBox(height: 20.h),
            _sectionLabel('Date Range'),
            SizedBox(height: 10.h),
            Row(
              children: [
                Expanded(
                  child: _dateField(
                    label: _startDate != null
                        ? DateFormat('d MMM yyyy').format(_startDate!)
                        : 'Start date',
                    isSet: _startDate != null,
                    onTap: () => _pickDate(isStart: true),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: _dateField(
                    label: _endDate != null
                        ? DateFormat('d MMM yyyy').format(_endDate!)
                        : 'End date',
                    isSet: _endDate != null,
                    onTap: () => _pickDate(isStart: false),
                  ),
                ),
              ],
            ),
            SizedBox(height: 28.h),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _apply,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryDefault,
                  foregroundColor: AppColors.white,
                  padding: EdgeInsets.symmetric(vertical: 16.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(32.r),
                  ),
                ),
                child: Text(
                  'Apply Filters',
                  style: AppTypography.bodyMdBold.copyWith(
                    color: AppColors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionLabel(String text) => Text(
        text,
        style: AppTypography.bodySmMedium.copyWith(
          color: AppColors.neutral400,
        ),
      );

  Widget _chip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryDefault : AppColors.white,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(
            color: selected ? AppColors.primaryDefault : AppColors.neutral25,
          ),
        ),
        child: Text(
          label,
          style: AppTypography.bodySmRegular.copyWith(
            color: selected ? AppColors.white : AppColors.neutralDefault,
          ),
        ),
      ),
    );
  }

  Widget _dateField({
    required String label,
    required bool isSet,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(color: AppColors.neutral25),
        ),
        child: Row(
          children: [
            Icon(Icons.calendar_today_outlined,
                size: 16.r, color: AppColors.neutral400),
            SizedBox(width: 8.w),
            Expanded(
              child: Text(
                label,
                style: AppTypography.bodySmRegular.copyWith(
                  color:
                      isSet ? AppColors.neutralDefault : AppColors.neutral200,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
