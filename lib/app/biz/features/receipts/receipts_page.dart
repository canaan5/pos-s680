import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gap/gap.dart';
import 'package:intl/intl.dart';

import '../../core/theme/colors.dart';
import '../../core/theme/icons.dart';
import '../../core/theme/spacing.dart';
import '../../core/theme/typography.dart';
import '../../core/widgets/app_page_header.dart';
import '../home/data/models/responses/dashboard_response.dart';
import '../home/presentation/providers/transaction_history_provider.dart';
import '../home/presentation/widgets/transaction_filter_bottom_sheet.dart';
import '../home/presentation/widgets/transaction_group_card.dart';
import '../home/presentation/widgets/transaction_mapper.dart';
import '../home/presentation/widgets/transaction_models.dart';

/// Receipts — a searchable, day-grouped feed of every business transaction.
/// Reads from [transactionHistoryProvider] (infinite scroll, search box,
/// filter sheet). Rows are grouped by day and tap through to the shareable
/// receipt via [TransactionGroupCard].
class ReceiptsPage extends ConsumerStatefulWidget {
  const ReceiptsPage({super.key});

  @override
  ConsumerState<ReceiptsPage> createState() => _ReceiptsPageState();
}

class _ReceiptsPageState extends ConsumerState<ReceiptsPage> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    ref
        .read(transactionHistoryProvider.notifier)
        .updateSearchQuery(_searchController.text);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      ref.read(transactionHistoryProvider.notifier).fetchMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final stateAsync = ref.watch(transactionHistoryProvider);
    final filtered = ref.watch(filteredTransactionHistoryProvider);

    return Scaffold(
      backgroundColor: AppColors.neutral25,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.sm.w),
              child: const AppPageHeader(
                title: 'Receipts',
                subtitle: 'View and share transaction receipts',
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.sm.w,
                AppSpacing.xs.h,
                AppSpacing.sm.w,
                AppSpacing.sm.h,
              ),
              child: _SearchBar(
                controller: _searchController,
                onFilterTap: () => TransactionFilterBottomSheet.show(context),
              ),
            ),
            Expanded(
              child: stateAsync.when(
                data: (state) {
                  if (filtered.isEmpty && !state.hasActiveFilters) {
                    return const _EmptyState();
                  }
                  if (filtered.isEmpty) {
                    return Center(
                      child: Text(
                        'No receipts match your filters.',
                        style: AppTypography.bodySmRegular.copyWith(
                          color: AppColors.neutral400,
                        ),
                      ),
                    );
                  }

                  final groups = _groupByDay(filtered);
                  return RefreshIndicator(
                    color: AppColors.primaryDefault,
                    onRefresh: () async =>
                        ref.invalidate(transactionHistoryProvider),
                    child: ListView.separated(
                      controller: _scrollController,
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.fromLTRB(
                        AppSpacing.sm.w,
                        8.h,
                        AppSpacing.sm.w,
                        AppSpacing.lg.h,
                      ),
                      itemCount: groups.length + (state.isLoadingMore ? 1 : 0),
                      separatorBuilder: (_, __) => Gap(24.h),
                      itemBuilder: (context, index) {
                        if (index == groups.length) {
                          return Padding(
                            padding: EdgeInsets.all(AppSpacing.sm.r),
                            child: const Center(
                              child: CircularProgressIndicator(
                                color: AppColors.primaryDefault,
                              ),
                            ),
                          );
                        }
                        return TransactionGroupCard(group: groups[index]);
                      },
                    ),
                  );
                },
                loading: () => const Center(
                  child: CircularProgressIndicator(
                    color: AppColors.primaryDefault,
                  ),
                ),
                error: (e, _) => _ErrorState(
                  onRetry: () => ref.invalidate(transactionHistoryProvider),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Groups rows into "Today" / "Yesterday" / "d MMMM yyyy" buckets, preserving
  /// the newest-first order the API already returns.
  List<TransactionGroup> _groupByDay(List<TransactionData> data) {
    final now = DateTime.now();
    final groups = <String, List<Transaction>>{};
    final order = <String>[];

    for (final tx in data) {
      final date = tx.createdAt.toLocal();
      final String label;
      if (_sameDay(date, now)) {
        label = 'Today';
      } else if (_sameDay(date, now.subtract(const Duration(days: 1)))) {
        label = 'Yesterday';
      } else {
        label = DateFormat('d MMMM yyyy').format(date);
      }

      if (!groups.containsKey(label)) {
        groups[label] = [];
        order.add(label);
      }
      groups[label]!.add(TransactionMapper.fromData(tx));
    }

    return [
      for (final label in order)
        TransactionGroup(dateLabel: label, transactions: groups[label]!),
    ];
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}

class _SearchBar extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onFilterTap;

  const _SearchBar({required this.controller, required this.onFilterTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48.h,
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.sm.w),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Row(
        children: [
          SvgPicture.asset(
            AppIcons.search,
            width: 20.r,
            height: 20.r,
            colorFilter: const ColorFilter.mode(
              AppColors.neutral400,
              BlendMode.srcIn,
            ),
          ),
          Gap(AppSpacing.xxs.w),
          Expanded(
            child: TextField(
              controller: controller,
              style: AppTypography.bodySmRegular.copyWith(
                color: AppColors.neutralDefault,
              ),
              decoration: InputDecoration(
                hintText: 'Search receipts',
                hintStyle: AppTypography.bodySmRegular.copyWith(
                  color: AppColors.neutral100,
                ),
                border: InputBorder.none, focusedBorder: InputBorder.none, enabledBorder: InputBorder.none, errorBorder: InputBorder.none, focusedErrorBorder: InputBorder.none, disabledBorder: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          Gap(AppSpacing.xxs.w),
          GestureDetector(
            onTap: onFilterTap,
            behavior: HitTestBehavior.opaque,
            child: SvgPicture.asset(
              AppIcons.filter,
              width: 20.r,
              height: 20.r,
              colorFilter: const ColorFilter.mode(
                AppColors.primaryDefault,
                BlendMode.srcIn,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SvgPicture.asset(
            AppIcons.emptyTransactions,
            width: 64.w,
            height: 64.w,
          ),
          Gap(AppSpacing.sm.h),
          Text(
            'No receipts yet',
            style: AppTypography.bodyLgBold.copyWith(
              color: AppColors.neutralDefault,
            ),
          ),
          Gap(AppSpacing.xxs.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.xl.w),
            child: Text(
              'Receipts from your POS, transfer, and bill transactions will appear here.',
              textAlign: TextAlign.center,
              style: AppTypography.bodySmRegular.copyWith(
                color: AppColors.neutral400,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final VoidCallback onRetry;
  const _ErrorState({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.cloud_off, size: 44.r, color: AppColors.neutral200),
          Gap(AppSpacing.xs.h),
          Text(
            "Couldn't load receipts",
            style: AppTypography.bodyMdMedium.copyWith(
              color: AppColors.neutralDefault,
            ),
          ),
          Gap(AppSpacing.xs.h),
          GestureDetector(
            onTap: onRetry,
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: AppSpacing.md.w,
                vertical: 10.h,
              ),
              decoration: BoxDecoration(
                color: AppColors.primaryDefault,
                borderRadius: BorderRadius.circular(32.r),
              ),
              child: Text(
                'Retry',
                style: AppTypography.bodySmMedium.copyWith(
                  color: AppColors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
