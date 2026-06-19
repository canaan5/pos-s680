import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/typography.dart';
import '../../../../core/theme/radius.dart';
import '../../../../core/theme/icons.dart';
import '../providers/transfer_provider.dart';
import '../../data/models/responses/bank_response.dart';

class BankSelectionSheet extends ConsumerStatefulWidget {
  const BankSelectionSheet({super.key});

  @override
  ConsumerState<BankSelectionSheet> createState() => _BankSelectionSheetState();
}

class _BankSelectionSheetState extends ConsumerState<BankSelectionSheet> {
  final TextEditingController _searchController = TextEditingController();
  List<BankResponse> _filteredBanks = [];
  List<BankResponse> _allBanks = [];

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_filterBanks);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filterBanks() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      if (query.isEmpty) {
        _filteredBanks = _allBanks;
      } else {
        _filteredBanks = _allBanks.where((bank) {
          return bank.name.toLowerCase().contains(query);
        }).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final banksAsync = ref.watch(bankListProvider);

    return Container(
      height: 700.h,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: AppRadius.md),
      ),
      child: Column(
        children: [
          // Handle
          Center(
            child: Container(
              margin: EdgeInsets.only(top: 8.h, bottom: 20.h),
              width: 32.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: AppColors.neutral200,
                borderRadius: BorderRadius.circular(100.r),
              ),
            ),
          ),

          // Search Field
          Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.sm.w),
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: AppSpacing.sm.w,
                vertical: 12.h,
              ),
              decoration: BoxDecoration(
                color: AppColors.neutral25,
                borderRadius: BorderRadius.all(AppRadius.md),
              ),
              child: Row(
                children: [
                  SvgPicture.asset(
                    AppIcons.search,
                    width: 20.w,
                    height: 20.w,
                    colorFilter: const ColorFilter.mode(
                      AppColors.neutral400,
                      BlendMode.srcIn,
                    ),
                  ),
                  Gap(10.w),
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: 'Search for a bank',
                        hintStyle: AppTypography.bodySmRegular.copyWith(
                          color: AppColors.neutral300,
                        ),
                        border: InputBorder.none, focusedBorder: InputBorder.none, enabledBorder: InputBorder.none, errorBorder: InputBorder.none, focusedErrorBorder: InputBorder.none, disabledBorder: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                      ),
                      style: AppTypography.bodySmRegular.copyWith(
                        color: AppColors.neutralDefault,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          Gap(AppSpacing.md.h),

          // Bank List
          Expanded(
            child: banksAsync.when(
              data: (banks) {
                if (_allBanks.isEmpty) {
                  _allBanks = banks;
                  _filteredBanks = banks;
                }

                // Allow filtering logic to run if search query exists significantly faster interaction
                if (_searchController.text.isNotEmpty &&
                    _filteredBanks.length == _allBanks.length &&
                    _allBanks.length > banks.length) {
                  // re-trigger filter if needed, but normally listener handles it.
                  // Just ensuring sync.
                }

                if (_filteredBanks.isEmpty) {
                  return Center(
                    child: Text(
                      'No banks found',
                      style: AppTypography.bodyMdRegular.copyWith(
                        color: AppColors.neutral400,
                      ),
                    ),
                  );
                }

                return ListView.separated(
                  padding: EdgeInsets.symmetric(horizontal: AppSpacing.sm.w),
                  itemCount: _filteredBanks.length,
                  separatorBuilder: (context, index) =>
                      Divider(color: AppColors.neutral50, height: 1),
                  itemBuilder: (context, index) {
                    final bank = _filteredBanks[index];
                    return ListTile(
                      contentPadding: EdgeInsets.symmetric(vertical: 4.h),
                      leading: Container(
                        width: 32.w,
                        height: 32.w,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.neutral50,
                        ),
                        // In a real app, use bank logo URL
                        child: Center(
                          child: SvgPicture.asset(
                            AppIcons.bankIcon,
                            width: 16.w,
                            colorFilter: ColorFilter.mode(
                              AppColors.neutral400,
                              BlendMode.srcIn,
                            ),
                          ),
                        ),
                      ),
                      title: Text(
                        bank.name,
                        style: AppTypography.bodySmRegular.copyWith(
                          color: AppColors.neutralDefault,
                        ),
                      ),
                      onTap: () {
                        ref
                            .read(transferProvider.notifier)
                            .updateBankCode(bank.code);
                        Navigator.pop(context, bank);
                      },
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) =>
                  Center(child: Text('Error loading banks: $err')),
            ),
          ),
        ],
      ),
    );
  }
}
