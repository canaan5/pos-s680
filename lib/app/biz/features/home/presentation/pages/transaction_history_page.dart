import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';

import 'package:kashpay_pos/app/biz/core/theme/colors.dart';
import 'package:kashpay_pos/app/biz/core/theme/icons.dart';
import 'package:kashpay_pos/app/biz/core/theme/typography.dart';
import 'package:kashpay_pos/app/biz/core/widgets/app_page_header.dart';
import 'package:kashpay_pos/app/biz/features/home/data/models/responses/dashboard_response.dart';
import 'package:kashpay_pos/app/biz/features/home/presentation/providers/transaction_history_provider.dart';
import 'package:kashpay_pos/app/biz/features/home/presentation/widgets/transaction_filter_bottom_sheet.dart';
import 'package:kashpay_pos/app/biz/features/home/presentation/widgets/transaction_group_card.dart';
import 'package:kashpay_pos/app/biz/features/home/presentation/widgets/transaction_mapper.dart';
import 'package:kashpay_pos/app/biz/features/home/presentation/widgets/transaction_models.dart';

/// Full transaction history for the active business. Reads from
/// `GET /business/transactions` via [transactionHistoryProvider]: infinite
/// scroll, a search box, and a filter sheet (type / status / date). Rows are
/// grouped by day and tap through to the shareable receipt.
class TransactionHistoryPage extends ConsumerStatefulWidget {
  const TransactionHistoryPage({super.key});

  @override
  ConsumerState<TransactionHistoryPage> createState() =>
      _TransactionHistoryPageState();
}

class _TransactionHistoryPageState
    extends ConsumerState<TransactionHistoryPage> {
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
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: const AppPageHeader(title: 'Transaction History'),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 16.h),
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
                        'No transactions match your filters.',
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
                      padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 24.h),
                      itemCount: groups.length + (state.isLoadingMore ? 1 : 0),
                      separatorBuilder: (_, __) => SizedBox(height: 24.h),
                      itemBuilder: (context, index) {
                        if (index == groups.length) {
                          return Padding(
                            padding: EdgeInsets.all(16.r),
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
      padding: EdgeInsets.symmetric(horizontal: 16.w),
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
          SizedBox(width: 8.w),
          Expanded(
            child: TextField(
              controller: controller,
              style: AppTypography.bodySmRegular.copyWith(
                color: AppColors.neutralDefault,
              ),
              decoration: InputDecoration(
                hintText: 'Search transactions',
                hintStyle: AppTypography.bodySmRegular.copyWith(
                  color: AppColors.neutral100,
                ),
                border: InputBorder.none, focusedBorder: InputBorder.none, enabledBorder: InputBorder.none, errorBorder: InputBorder.none, focusedErrorBorder: InputBorder.none, disabledBorder: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          SizedBox(width: 8.w),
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
          SizedBox(height: 16.h),
          Text(
            'No transactions yet',
            style: AppTypography.bodyLgBold.copyWith(
              color: AppColors.neutralDefault,
            ),
          ),
          SizedBox(height: 8.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 40.w),
            child: Text(
              'Your business transactions will show up here once you start sending or receiving money.',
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
          SizedBox(height: 12.h),
          Text(
            "Couldn't load transactions",
            style: AppTypography.bodyMdMedium.copyWith(
              color: AppColors.neutralDefault,
            ),
          ),
          SizedBox(height: 12.h),
          GestureDetector(
            onTap: onRetry,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 10.h),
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
