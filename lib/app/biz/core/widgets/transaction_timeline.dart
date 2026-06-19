import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gap/gap.dart';
import 'package:intl/intl.dart';
import '../models/timeline_event.dart';
import '../theme/colors.dart';
import '../theme/icons.dart';
import '../theme/typography.dart';

class TransactionTimeline extends StatelessWidget {
  final List<TimelineEvent> events;

  const TransactionTimeline({super.key, required this.events});

  @override
  Widget build(BuildContext context) {
    if (events.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (int i = 0; i < events.length; i++) ...[
          _buildTimelineItem(events[i]),
          if (i < events.length - 1) ...[Gap(4.h), _buildConnector(), Gap(4.h)],
        ],
      ],
    );
  }

  Widget _buildTimelineItem(TimelineEvent event) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Checkmark Container
        Container(
          width: 32.w,
          height: 32.w,
          decoration: const BoxDecoration(
            color: AppColors.success50, // #E6F7EF
            shape: BoxShape.circle,
          ),
          child: Center(
            child: SvgPicture.asset(
              AppIcons.verify,
              width: 16.w,
              height: 16.w,
              colorFilter: const ColorFilter.mode(
                AppColors.successDefault,
                BlendMode.srcIn,
              ),
            ),
          ),
        ),
        Gap(4.w), // Gap 4px
        // Content Container
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                event.title,
                style: AppTypography.bodyXsMedium.copyWith(
                  color: AppColors.neutral800, // #343434
                ),
              ),
              Gap(1.h), // Gap 1px
              Text(
                _formatTimestamp(event.timestamp),
                style: AppTypography.bodyXsRegular.copyWith(
                  fontSize: 10.sp,
                  color: AppColors.neutral200, // neutrals/200
                  letterSpacing: -0.48,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildConnector() {
    return Padding(
      padding: EdgeInsets.only(left: 15.w), // aligned with center of 32w circle
      child: Container(
        width: 2.w,
        height: 24.h,
        decoration: BoxDecoration(
          color: AppColors.success700, // success/700
          borderRadius: BorderRadius.circular(20.r),
        ),
      ),
    );
  }

  String _formatTimestamp(String timestamp) {
    try {
      final dateTime = DateTime.parse(timestamp);
      final formatter = DateFormat('MMM dd, yyyy \'at\' hh:mma');
      return formatter.format(dateTime);
    } catch (e) {
      return timestamp;
    }
  }
}
