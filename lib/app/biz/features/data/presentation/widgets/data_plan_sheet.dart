import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gap/gap.dart';

import '../../../../core/theme/colors.dart';
import '../../../../core/theme/icons.dart';
import '../../../../core/theme/typography.dart';
import '../../data/models/data_plan.dart';

class DataPlanSheet extends StatefulWidget {
  final List<DataPlan> plans;
  final Function(DataPlan) onSelect;

  const DataPlanSheet({super.key, required this.plans, required this.onSelect});

  @override
  State<DataPlanSheet> createState() => _DataPlanSheetState();
}

class _DataPlanSheetState extends State<DataPlanSheet> {
  late List<DataPlan> _filteredPlans;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _filteredPlans = widget.plans;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filterPlans(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredPlans = widget.plans;
      } else {
        _filteredPlans = widget.plans.where((plan) {
          final searchLower = query.toLowerCase();
          return plan.name.toLowerCase().contains(searchLower) ||
              plan.dataAmount.toLowerCase().contains(searchLower) ||
              plan.amount.toString().contains(searchLower);
        }).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 600.h, // Fixed height or max height
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24.r),
          topRight: Radius.circular(24.r),
        ),
      ),
      padding: EdgeInsets.fromLTRB(24.w, 8.h, 24.w, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 37.w,
              height: 5.h,
              decoration: BoxDecoration(
                color: AppColors.neutral300,
                borderRadius: BorderRadius.circular(100.r),
              ),
            ),
          ),
          Gap(24.h),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: SvgPicture.asset(
                  AppIcons.arrowLeft,
                  colorFilter: const ColorFilter.mode(
                    AppColors.black,
                    BlendMode.srcIn,
                  ),
                ),
              ),
              Gap(16.w),
              Text(
                'Data Plans',
                style: AppTypography.headingH7.copyWith(
                  color: AppColors.neutralDefault,
                ),
              ),
            ],
          ),
          Gap(16.h),
          // Search Bar
          Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            decoration: BoxDecoration(
              color: AppColors.neutral25,
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Row(
              children: [
                SvgPicture.asset(AppIcons.search),
                Gap(8.w),
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    onChanged: _filterPlans,
                    style: AppTypography.bodySmRegular.copyWith(
                      color: AppColors.neutralDefault,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Search for plan',
                      hintStyle: AppTypography.bodySmRegular.copyWith(
                        color: AppColors.textDisabled,
                      ),
                      border: InputBorder.none, focusedBorder: InputBorder.none, enabledBorder: InputBorder.none, errorBorder: InputBorder.none, focusedErrorBorder: InputBorder.none, disabledBorder: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(vertical: 12.h),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Gap(24.h),
          Expanded(
            child: _filteredPlans.isEmpty
                ? Center(
                    child: Text(
                      'No plans found',
                      style: AppTypography.bodySmRegular.copyWith(
                        color: AppColors.neutral500,
                      ),
                    ),
                  )
                : ListView.separated(
                    itemCount: _filteredPlans.length,
                    separatorBuilder: (context, index) => Gap(12.h),
                    itemBuilder: (context, index) {
                      final plan = _filteredPlans[index];
                      return GestureDetector(
                        onTap: () {
                          widget.onSelect(plan);
                          Navigator.pop(context);
                        },
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 16.w,
                            vertical: 16.h,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(color: AppColors.neutral100),
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    plan.dataAmount,
                                    style: AppTypography.headingH7.copyWith(
                                      fontSize: 14.sp,
                                    ),
                                  ),
                                  Gap(4.h),
                                  Text(
                                    plan.duration, // Bringing back duration as it fits in List
                                    style: AppTypography.bodyXsRegular.copyWith(
                                      color: AppColors.neutral500,
                                    ),
                                  ),
                                ],
                              ),
                              Text(
                                '₦${plan.amount.toStringAsFixed(0)}',
                                style: AppTypography.bodySmMedium.copyWith(
                                  color: AppColors.primaryDefault,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
          Gap(24.h),
        ],
      ),
    );
  }
}
