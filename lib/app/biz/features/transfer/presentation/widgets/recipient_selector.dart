import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/typography.dart';
import '../../../../core/theme/radius.dart';
import '../../../../core/widgets/glass_card.dart';
import '../providers/transfer_provider.dart';
import '../../data/models/responses/beneficiary_response.dart';

class RecipientSelector extends ConsumerStatefulWidget {
  final Function(BeneficiaryResponse) onSelect;

  const RecipientSelector({super.key, required this.onSelect});

  @override
  ConsumerState<RecipientSelector> createState() => _RecipientSelectorState();
}

class _RecipientSelectorState extends ConsumerState<RecipientSelector>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final beneficiariesAsync = ref.watch(beneficiariesProvider);

    return GlassCard.glass(
      padding: EdgeInsets.all(AppSpacing.sm.w),
      borderRadius: BorderRadius.all(AppRadius.md),
      child: Column(
        children: [
          // Custom Tab Bar
          Container(
            height: 40.h,
            padding: EdgeInsets.all(4.w),
            decoration: BoxDecoration(
              color: AppColors.white.withValues(alpha: 0.1),
              borderRadius: BorderRadius.all(AppRadius.sm),
            ),
            child: TabBar(
              controller: _tabController,
              indicator: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.all(AppRadius.sm),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 4,
                  ),
                ],
              ),
              labelColor: AppColors.neutralDefault,
              unselectedLabelColor: AppColors.neutralDefault.withValues(
                alpha: 0.6,
              ),
              labelStyle: AppTypography.bodySmMedium,
              indicatorSize: TabBarIndicatorSize.tab,
              dividerColor: Colors.transparent,
              tabs: const [
                Tab(text: 'Recent'),
                Tab(text: 'Beneficiaries'),
              ],
            ),
          ),
          Gap(AppSpacing.sm.h),

          // Search Bar
          GlassCard.white(
            height: 44.h,
            borderRadius: BorderRadius.all(AppRadius.md),
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.sm.w),
            opacity: 0.5,
            borderColor: Colors.transparent,
            child: Row(
              children: [
                Icon(Icons.search, color: AppColors.neutral400, size: 20.h),
                Gap(AppSpacing.xs.w),
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    style: AppTypography.bodySmRegular,
                    decoration: InputDecoration(
                      hintText: 'Search name or account',
                      hintStyle: AppTypography.bodySmRegular.copyWith(
                        color: AppColors.neutral400,
                      ),
                      border: InputBorder.none, focusedBorder: InputBorder.none, enabledBorder: InputBorder.none, errorBorder: InputBorder.none, focusedErrorBorder: InputBorder.none, disabledBorder: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Gap(AppSpacing.sm.h),

          // List View
          SizedBox(
            height: 300.h,
            child: beneficiariesAsync.when(
              data: (beneficiaries) {
                // TODO: Implement filtering based on search text and tab
                if (beneficiaries.isEmpty) {
                  return _buildEmptyState();
                }
                return ListView.separated(
                  itemCount: beneficiaries.length,
                  padding: EdgeInsets.zero,
                  separatorBuilder: (context, index) => Gap(AppSpacing.xs.h),
                  itemBuilder: (context, index) {
                    final beneficiary = beneficiaries[index];
                    return _buildBeneficiaryItem(beneficiary);
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => _buildEmptyState(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.people_outline, size: 48.h, color: AppColors.neutral300),
          Gap(AppSpacing.sm.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg.w),
            child: Text(
              'Your recent contacts will show up here for faster transfers next time.',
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

  Widget _buildBeneficiaryItem(BeneficiaryResponse beneficiary) {
    return GestureDetector(
      onTap: () => widget.onSelect(beneficiary),
      child: GlassCard.white(
        padding: EdgeInsets.all(AppSpacing.xs.w),
        borderRadius: BorderRadius.all(AppRadius.sm),
        opacity: 0.3,
        borderColor: Colors.transparent,
        child: Row(
          children: [
            Container(
              width: 40.r,
              height: 40.r,
              decoration: BoxDecoration(
                color: AppColors.primary50,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  beneficiary.accountName.isNotEmpty
                      ? beneficiary.accountName[0].toUpperCase()
                      : '?',
                  style: AppTypography.bodySmBold.copyWith(
                    color: AppColors.primaryDefault,
                  ),
                ),
              ),
            ),
            Gap(AppSpacing.sm.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    beneficiary.accountName,
                    style: AppTypography.bodySmBold.copyWith(
                      color: AppColors.neutralDefault,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Gap(2.h),
                  Text(
                    '${beneficiary.bankName} • ${beneficiary.accountNumber}',
                    style: AppTypography.bodyXsRegular.copyWith(
                      color: AppColors.neutral600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: AppColors.neutral400, size: 20.h),
          ],
        ),
      ),
    );
  }
}
