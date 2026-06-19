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
import '../../../../core/utils/bank_icon_helper.dart';
import '../providers/transfer_provider.dart';
import '../../data/models/responses/bank_response.dart';

class SelectBankScreen extends ConsumerStatefulWidget {
  const SelectBankScreen({super.key, this.excludeBankCode});

  /// When set, a bank with this code is hidden from the list (used by the
  /// "Other Banks" transfer flow to exclude Cashbridge MFB).
  final String? excludeBankCode;

  @override
  ConsumerState<SelectBankScreen> createState() => _SelectBankScreenState();
}

class _SelectBankScreenState extends ConsumerState<SelectBankScreen> {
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

  /// Drops the excluded bank (e.g. Cashbridge MFB on the "Other Banks" flow).
  List<BankResponse> _applyExclude(List<BankResponse> banks) {
    final code = widget.excludeBankCode;
    if (code == null) return banks;
    return banks.where((b) => b.code != code).toList();
  }

  void _filterBanks() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      if (query.isEmpty) {
        _filteredBanks = _allBanks;
      } else {
        _filteredBanks = _allBanks
            .where((bank) => bank.name.toLowerCase().contains(query))
            .toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final banksAsync = ref.watch(bankListProvider);
    final likelyBanksAsync = ref.watch(likelyBanksProvider);
    final isSearching = _searchController.text.isNotEmpty;

    return Scaffold(
      backgroundColor: AppColors.neutral25,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: AppSpacing.sm.w,
              ).copyWith(top: AppSpacing.sm.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 32.w,
                      height: 32.w,
                      decoration: const BoxDecoration(
                        color: AppColors.neutralWhite,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: SvgPicture.asset(
                          AppIcons.arrowLeft,
                          width: 20.w,
                          height: 20.w,
                          colorFilter: const ColorFilter.mode(
                            AppColors.neutralDefault,
                            BlendMode.srcIn,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Gap(AppSpacing.sm.h),
                  Text(
                    'Select Bank',
                    style: AppTypography.headingH7.copyWith(
                      color: AppColors.neutralDefault,
                    ),
                  ),
                ],
              ),
            ),

            Gap(AppSpacing.smd.h),

            // Likely Banks Section (shown only when not searching)
            if (!isSearching)
              likelyBanksAsync.when(
                data: (likelyBanksRaw) {
                  final likelyBanks = _applyExclude(likelyBanksRaw);
                  if (likelyBanks.isEmpty) return const SizedBox.shrink();
                  return _LikelyBanksSection(
                    banks: likelyBanks,
                    onBankSelected: (bank) {
                      ref
                          .read(transferProvider.notifier)
                          .updateBankCode(bank.code);
                      Navigator.pop(context, bank);
                    },
                  );
                },
                loading: () => const SizedBox.shrink(),
                error: (_, __) => const SizedBox.shrink(),
              ),

            // Search + Bank List Card
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: AppSpacing.sm.w),
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.neutralWhite,
                    borderRadius: BorderRadius.all(AppRadius.md),
                  ),
                  child: Column(
                    children: [
                      // Search Field
                      Padding(
                        padding: EdgeInsets.all(AppSpacing.xs.w),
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
                                  AppColors.neutral300,
                                  BlendMode.srcIn,
                                ),
                              ),
                              Gap(10.w),
                              Expanded(
                                child: TextField(
                                  controller: _searchController,
                                  decoration: InputDecoration(
                                    hintText: 'Search for a bank',
                                    hintStyle: AppTypography.bodySmRegular
                                        .copyWith(color: AppColors.neutral300),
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

                      // Bank List
                      Expanded(
                        child: banksAsync.when(
                          data: (banksRaw) {
                            final banks = _applyExclude(banksRaw);
                            if (_allBanks.isEmpty) {
                              WidgetsBinding.instance.addPostFrameCallback((_) {
                                if (mounted) {
                                  setState(() {
                                    _allBanks = banks;
                                    _filteredBanks = banks;
                                  });
                                }
                              });
                            }

                            final displayList =
                                _filteredBanks.isNotEmpty ||
                                    _searchController.text.isNotEmpty
                                ? _filteredBanks
                                : banks;

                            if (displayList.isEmpty) {
                              return Center(
                                child: Text(
                                  'No banks found',
                                  style: AppTypography.bodySmRegular.copyWith(
                                    color: AppColors.neutral400,
                                  ),
                                ),
                              );
                            }

                            return ListView.builder(
                              padding: EdgeInsets.symmetric(
                                horizontal: AppSpacing.xs.w,
                              ),
                              itemCount: displayList.length,
                              itemBuilder: (context, index) {
                                final bank = displayList[index];
                                return _BankListItem(
                                  bank: bank,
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
                          loading: () =>
                              const Center(child: CircularProgressIndicator()),
                          error: (err, stack) => Center(
                            child: Text(
                              'Error loading banks',
                              style: AppTypography.bodySmRegular.copyWith(
                                color: AppColors.neutral400,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            Gap(AppSpacing.sm.h),
          ],
        ),
      ),
    );
  }
}

// ─── Likely Banks Section ────────────────────────────────────────────────────

class _LikelyBanksSection extends StatelessWidget {
  final List<BankResponse> banks;
  final void Function(BankResponse) onBankSelected;

  const _LikelyBanksSection({
    required this.banks,
    required this.onBankSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: AppSpacing.sm.w,
        right: AppSpacing.sm.w,
        bottom: AppSpacing.xs.h,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Likely Banks',
            style: AppTypography.bodyXsMedium.copyWith(
              color: AppColors.neutral400,
            ),
          ),
          Gap(AppSpacing.xs.h),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: banks
                  .map(
                    (bank) => Padding(
                      padding: EdgeInsets.only(right: AppSpacing.xs.w),
                      child: _LikelyBankChip(
                        bank: bank,
                        onTap: () => onBankSelected(bank),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _LikelyBankChip extends StatelessWidget {
  final BankResponse bank;
  final VoidCallback onTap;

  const _LikelyBankChip({required this.bank, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.xs.w,
          vertical: 8.h,
        ),
        decoration: BoxDecoration(
          color: AppColors.neutralWhite,
          borderRadius: BorderRadius.circular(AppRadius.sm.x),
          border: Border.all(color: AppColors.neutral100, width: 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _BankLogo(bank: bank, size: 24.w),
            Gap(6.w),
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: 90.w),
              child: Text(
                bank.name,
                style: AppTypography.bodyXsMedium.copyWith(
                  color: AppColors.neutral700,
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

// ─── Bank List Item ───────────────────────────────────────────────────────────

class _BankListItem extends StatelessWidget {
  final BankResponse bank;
  final VoidCallback onTap;

  const _BankListItem({required this.bank, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final bool hasNetworkIssue = !bank.supportsNip;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 12.h),
        child: Row(
          children: [
            // Bank Logo
            _BankLogo(bank: bank),
            Gap(12.w),
            // Bank Name + optional network status
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    bank.name,
                    style: AppTypography.bodySmMedium.copyWith(
                      color: AppColors.neutral700,
                    ),
                  ),
                  if (hasNetworkIssue) ...[
                    Gap(2.h),
                    Row(
                      children: [
                        Icon(
                          Icons.signal_cellular_alt,
                          size: 14.w,
                          color: AppColors.neutral300,
                        ),
                        Gap(4.w),
                        Text(
                          'Unstable Network',
                          style: AppTypography.bodyXsRegular.copyWith(
                            color: AppColors.neutral300,
                            fontSize: 10,
                          ),
                        ),
                        Gap(4.w),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 6.w,
                            vertical: 2.h,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFBE6E8),
                            borderRadius: BorderRadius.circular(32.r),
                          ),
                          child: Text(
                            '50%',
                            style: AppTypography.bodyXsMedium.copyWith(
                              color: const Color(0xFFC30019),
                              fontSize: 10,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            // Chevron
            Icon(Icons.chevron_right, size: 20.w, color: AppColors.neutral300),
          ],
        ),
      ),
    );
  }
}

// ─── Bank Logo ────────────────────────────────────────────────────────────────

class _BankLogo extends StatelessWidget {
  final BankResponse bank;
  final double? size;

  const _BankLogo({required this.bank, this.size});

  @override
  Widget build(BuildContext context) {
    final logoSize = size ?? 40.w;
    final localIcon = BankIconHelper.getIconPath(bank.name);

    return Container(
      width: logoSize,
      height: logoSize,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.neutral25,
      ),
      clipBehavior: Clip.antiAlias,
      child: localIcon != null
          ? Image.asset(
              localIcon,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => _FallbackBankIcon(size: logoSize),
            )
          : (bank.logoUrl != null && bank.logoUrl!.isNotEmpty)
          ? Image.network(
              bank.logoUrl!,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => _FallbackBankIcon(size: logoSize),
            )
          : _FallbackBankIcon(size: logoSize),
    );
  }
}

class _FallbackBankIcon extends StatelessWidget {
  final double? size;
  const _FallbackBankIcon({this.size});

  @override
  Widget build(BuildContext context) {
    final s = size ?? 40.w;
    return SvgPicture.asset(
      AppIcons.bankIcon,
      width: s,
      height: s,
      fit: BoxFit.cover,
    );
  }
}
