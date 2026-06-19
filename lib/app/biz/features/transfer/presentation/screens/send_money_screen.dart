import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
import '../../../../core/widgets/primary_button.dart';

import '../../data/models/responses/bank_response.dart';
import '../../data/models/responses/beneficiary_response.dart';
import '../../data/models/responses/validate_account_response.dart';
import '../providers/transfer_provider.dart';
import 'select_bank_screen.dart';
import 'transfer_amount_screen.dart';

class SendMoneyScreen extends ConsumerStatefulWidget {
  const SendMoneyScreen({super.key, this.excludeBankCode});

  /// When set, this bank code is hidden from bank selection (used by the
  /// "Other Banks" transfer flow to exclude Cashbridge MFB).
  final String? excludeBankCode;

  @override
  ConsumerState<SendMoneyScreen> createState() => _SendMoneyScreenState();
}

class _SendMoneyScreenState extends ConsumerState<SendMoneyScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _accountController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _accountFocus = FocusNode();
  late TabController _tabController;

  BankResponse? _selectedBank;
  bool _isValidating = false;
  bool _isLoadingLikelyBanks = false;
  List<BankResponse> _likelyBanks = [];
  String _searchQuery = '';

  // The (account|bankCode) combo that has already been resolved successfully —
  // prevents duplicate network calls on incidental rebuilds while still
  // re-resolving when either side changes.
  String? _validatedKey;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _accountController.addListener(_onAccountChanged);
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text;
      });
    });
  }

  @override
  void dispose() {
    _accountController.dispose();
    _searchController.dispose();
    _accountFocus.dispose();
    _tabController.dispose();
    super.dispose();
  }

  String get _account => _accountController.text.trim();

  String _keyFor(String account, String bankCode) => '$account|$bankCode';

  void _onAccountChanged() {
    final account = _account;

    // Any edit invalidates a previous resolution.
    final notifier = ref.read(transferProvider.notifier);
    final state = ref.read(transferProvider);
    if (state.validatedAccount != null || state.error != null) {
      notifier.clearValidatedAccount();
    }
    _validatedKey = null;

    setState(() {});

    if (account.isEmpty) {
      // Full reset: drop the bank too so the user can start over cleanly.
      if (_selectedBank != null || _likelyBanks.isNotEmpty) {
        setState(() {
          _selectedBank = null;
          _likelyBanks = [];
        });
      }
      return;
    }

    if (account.length < 10) {
      // Mid-edit: keep the bank in case this is just a typo correction.
      return;
    }

    if (_selectedBank == null) {
      _fetchLikelyBanks();
    } else {
      _validateAccount(account, _selectedBank!.code);
    }
  }

  Future<void> _fetchLikelyBanks() async {
    if (_isLoadingLikelyBanks) return;
    setState(() {
      _isLoadingLikelyBanks = true;
      _likelyBanks = [];
    });
    try {
      ref.invalidate(likelyBanksProvider);
      final banks = await ref.read(likelyBanksProvider.future);
      if (!mounted) return;
      setState(() {
        _likelyBanks = widget.excludeBankCode == null
            ? banks
            : banks
                .where((b) => b.code != widget.excludeBankCode)
                .toList();
        _isLoadingLikelyBanks = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _likelyBanks = [];
        _isLoadingLikelyBanks = false;
      });
    }
  }

  Future<void> _validateAccount(String accountNumber, String bankCode) async {
    final key = _keyFor(accountNumber, bankCode);
    if (_isValidating) return;
    if (_validatedKey == key) return;

    FocusScope.of(context).unfocus();
    setState(() => _isValidating = true);
    final success = await ref
        .read(transferProvider.notifier)
        .validateAccount(accountNumber, bankCode);
    if (!mounted) return;
    setState(() {
      _isValidating = false;
      _validatedKey = success ? key : null;
    });
  }

  void _onBankSelected(BankResponse bank) {
    setState(() {
      _selectedBank = bank;
      _likelyBanks = [];
    });
    ref.read(transferProvider.notifier).clearValidatedAccount();
    _validatedKey = null;
    if (_account.length == 10) {
      _validateAccount(_account, bank.code);
    }
  }

  Future<void> _onChangeBank() async {
    final result = await Navigator.push<BankResponse>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            SelectBankScreen(excludeBankCode: widget.excludeBankCode),
      ),
    );
    if (result == null || !mounted) return;
    _onBankSelected(result);
  }

  Future<void> _openBankSearch() => _onChangeBank();

  void _onBeneficiarySelected(BeneficiaryResponse beneficiary) {
    final bank = BankResponse(
      name: beneficiary.bankName,
      code: beneficiary.bankCode,
      logoUrl: beneficiary.avatarUrl,
      isActive: true,
      supportsNip: true,
    );
    setState(() {
      _accountController.text = beneficiary.accountNumber;
      _accountController.selection = TextSelection.fromPosition(
        TextPosition(offset: _accountController.text.length),
      );
      _selectedBank = bank;
      _likelyBanks = [];
    });
    ref.read(transferProvider.notifier).clearValidatedAccount();
    _validatedKey = null;
    if (beneficiary.accountNumber.length == 10) {
      _validateAccount(beneficiary.accountNumber, bank.code);
    }
  }

  void _onContinue() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const TransferAmountScreen()),
    );
  }

  void _clearAccount() {
    _accountController.clear();
    _accountFocus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final transferState = ref.watch(transferProvider);
    final beneficiariesAsync = ref.watch(beneficiariesProvider);

    final account = _account;
    final hasFullAccount = account.length == 10;
    final hasBank = _selectedBank != null;
    final validated = transferState.validatedAccount;
    final hasError = !_isValidating && transferState.error != null;
    final canContinue =
        hasFullAccount && hasBank && validated != null && !_isValidating;

    final showLikelyBanks = hasFullAccount && !hasBank;
    final showBeneficiaries = account.isEmpty && !hasBank;

    return Scaffold(
      backgroundColor: AppColors.neutral25,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header ──────────────────────────────────────────────────────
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
                    'Send Money',
                    style: AppTypography.headingH7.copyWith(
                      color: AppColors.neutralDefault,
                    ),
                  ),
                ],
              ),
            ),

            Gap(AppSpacing.smd.h),

            // ── Scrollable content ──────────────────────────────────────────
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: AppSpacing.sm.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildAccountCard(hasFullAccount: hasFullAccount),
                    Gap(AppSpacing.smd.h),

                    if (hasBank) ...[
                      _buildSelectedBankCard(
                        validated: validated,
                        errorMessage: hasError ? transferState.error : null,
                        hasFullAccount: hasFullAccount,
                      ),
                      Gap(AppSpacing.smd.h),
                    ],

                    if (showLikelyBanks)
                      _buildLikelyBanksCard()
                    else if (showBeneficiaries)
                      _buildBeneficiariesCard(beneficiariesAsync),

                    Gap(AppSpacing.md.h),
                  ],
                ),
              ),
            ),

            // ── Sticky Continue CTA ─────────────────────────────────────────
            Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.sm.w,
                AppSpacing.xs.h,
                AppSpacing.sm.w,
                AppSpacing.sm.h,
              ),
              child: PrimaryButton(
                label: 'Continue',
                isLoading: _isValidating,
                onPressed: canContinue ? _onContinue : null,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Account number card ──────────────────────────────────────────────────
  Widget _buildAccountCard({required bool hasFullAccount}) {
    return Container(
      padding: EdgeInsets.all(AppSpacing.xs.w),
      decoration: BoxDecoration(
        color: AppColors.neutralWhite,
        borderRadius: BorderRadius.all(AppRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Account Number',
            style: AppTypography.bodyXsRegular.copyWith(
              color: AppColors.neutral800,
            ),
          ),
          Gap(4.h),
          Container(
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
                Expanded(
                  child: TextField(
                    controller: _accountController,
                    focusNode: _accountFocus,
                    autofocus: true,
                    keyboardType: TextInputType.number,
                    maxLength: 10,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                    decoration: InputDecoration(
                      hintText: 'Enter 10-digit account number',
                      hintStyle: AppTypography.bodySmRegular.copyWith(
                        color: AppColors.neutral300,
                      ),
                      border: InputBorder.none, focusedBorder: InputBorder.none, enabledBorder: InputBorder.none, errorBorder: InputBorder.none, focusedErrorBorder: InputBorder.none, disabledBorder: InputBorder.none,
                      isDense: true,
                      counterText: '',
                      contentPadding: EdgeInsets.zero,
                    ),
                    style: AppTypography.bodySmMedium.copyWith(
                      color: AppColors.neutralDefault,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
                if (_account.isNotEmpty)
                  GestureDetector(
                    onTap: _clearAccount,
                    behavior: HitTestBehavior.opaque,
                    child: Padding(
                      padding: EdgeInsets.only(left: 8.w),
                      child: Icon(
                        Icons.cancel,
                        size: 18.w,
                        color: AppColors.neutral300,
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // Likely-banks search hint (no bank yet, still typing)
          if (!hasFullAccount && _selectedBank == null && _account.isNotEmpty)
            Padding(
              padding: EdgeInsets.only(top: AppSpacing.sm.h),
              child: Text(
                '${10 - _account.length} more digit${10 - _account.length == 1 ? '' : 's'} to find banks',
                style: AppTypography.bodyXsRegular.copyWith(
                  color: AppColors.neutral400,
                ),
              ),
            ),

          if (hasFullAccount && _selectedBank == null && _isLoadingLikelyBanks)
            Padding(
              padding: EdgeInsets.only(top: AppSpacing.sm.h),
              child: Row(
                children: [
                  SizedBox(
                    width: 16.w,
                    height: 16.w,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.primaryDefault,
                    ),
                  ),
                  Gap(8.w),
                  Text(
                    'Finding likely banks…',
                    style: AppTypography.bodySmRegular.copyWith(
                      color: AppColors.neutral600,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  // ─── Selected bank + verification status card ─────────────────────────────
  Widget _buildSelectedBankCard({
    required ValidateAccountResponse? validated,
    required String? errorMessage,
    required bool hasFullAccount,
  }) {
    final bank = _selectedBank!;
    final localIcon = BankIconHelper.getIconPath(bank.name);

    return Container(
      padding: EdgeInsets.all(AppSpacing.sm.w),
      decoration: BoxDecoration(
        color: AppColors.neutralWhite,
        borderRadius: BorderRadius.all(AppRadius.md),
        border: Border.all(
          color: validated != null
              ? AppColors.success50
              : errorMessage != null
                  ? AppColors.error700.withValues(alpha: 0.2)
                  : AppColors.neutral25,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40.w,
                height: 40.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.neutral25,
                ),
                clipBehavior: Clip.antiAlias,
                child: localIcon != null
                    ? Image.asset(
                        localIcon,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => SvgPicture.asset(
                          AppIcons.bankIcon,
                          fit: BoxFit.cover,
                        ),
                      )
                    : SvgPicture.asset(AppIcons.bankIcon, fit: BoxFit.cover),
              ),
              Gap(12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'BANK',
                      style: AppTypography.bodyXsRegular.copyWith(
                        color: AppColors.neutral400,
                        letterSpacing: 1.5,
                        fontSize: 10,
                      ),
                    ),
                    Gap(2.h),
                    Text(
                      bank.name,
                      style: AppTypography.bodySmMedium.copyWith(
                        color: AppColors.neutral800,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: _isValidating ? null : _onChangeBank,
                style: TextButton.styleFrom(
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 6.h,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  foregroundColor: AppColors.primaryDefault,
                ),
                child: Text(
                  'Change',
                  style: AppTypography.bodySmMedium.copyWith(
                    color: _isValidating
                        ? AppColors.neutral300
                        : AppColors.primaryDefault,
                  ),
                ),
              ),
            ],
          ),

          // Status row
          Padding(
            padding: EdgeInsets.only(top: AppSpacing.sm.h),
            child: _buildStatusRow(
              validated: validated,
              errorMessage: errorMessage,
              hasFullAccount: hasFullAccount,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusRow({
    required ValidateAccountResponse? validated,
    required String? errorMessage,
    required bool hasFullAccount,
  }) {
    if (_isValidating) {
      return Row(
        children: [
          SizedBox(
            width: 16.w,
            height: 16.w,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColors.primaryDefault,
            ),
          ),
          Gap(8.w),
          Text(
            'Verifying account…',
            style: AppTypography.bodySmRegular.copyWith(
              color: AppColors.neutral600,
            ),
          ),
        ],
      );
    }

    if (validated != null) {
      return Container(
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.sm.w,
          vertical: 10.h,
        ),
        decoration: BoxDecoration(
          color: AppColors.success50,
          borderRadius: BorderRadius.all(AppRadius.sm),
        ),
        child: Row(
          children: [
            Icon(
              Icons.check_circle_rounded,
              size: 18.w,
              color: AppColors.successDefault,
            ),
            Gap(8.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    validated.accountName.toUpperCase(),
                    style: AppTypography.bodySmMedium.copyWith(
                      color: AppColors.success800,
                    ),
                  ),
                  Gap(2.h),
                  Text(
                    'Account verified',
                    style: AppTypography.bodyXsRegular.copyWith(
                      color: AppColors.success700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    if (errorMessage != null) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.error_outline_rounded,
            size: 16.w,
            color: AppColors.error700,
          ),
          Gap(8.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  errorMessage,
                  style: AppTypography.bodySmRegular.copyWith(
                    color: AppColors.error700,
                  ),
                ),
                Gap(4.h),
                Text(
                  'Check the account number or try a different bank.',
                  style: AppTypography.bodyXsRegular.copyWith(
                    color: AppColors.neutral600,
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }

    return Row(
      children: [
        Icon(
          Icons.info_outline_rounded,
          size: 16.w,
          color: AppColors.neutral400,
        ),
        Gap(8.w),
        Expanded(
          child: Text(
            hasFullAccount
                ? 'Tap Continue once the account is verified.'
                : 'Enter a 10-digit account number to verify.',
            style: AppTypography.bodyXsRegular.copyWith(
              color: AppColors.neutral600,
            ),
          ),
        ),
      ],
    );
  }

  // ─── Likely banks card ────────────────────────────────────────────────────
  Widget _buildLikelyBanksCard() {
    return Container(
      padding: EdgeInsets.all(AppSpacing.xs.w),
      decoration: BoxDecoration(
        color: AppColors.neutralWhite,
        borderRadius: BorderRadius.all(AppRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(8.w, 8.h, 8.w, 0),
            child: Text(
              'SELECT A BANK TO SEND TO',
              style: AppTypography.bodyXsMedium.copyWith(
                color: AppColors.neutralDefault,
                letterSpacing: 2,
                fontSize: 12,
                fontFamily: AppTypography.clashDisplay,
              ),
            ),
          ),
          Gap(AppSpacing.xs.h),

          if (_isLoadingLikelyBanks)
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: 8.w,
                vertical: 12.h,
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 16.w,
                    height: 16.w,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.primaryDefault,
                    ),
                  ),
                  Gap(8.w),
                  Text(
                    'Finding likely banks…',
                    style: AppTypography.bodySmRegular.copyWith(
                      color: AppColors.neutral600,
                    ),
                  ),
                ],
              ),
            )
          else
            ..._likelyBanks.map(
              (bank) => _LikelyBankRow(
                bank: bank,
                onTap: () => _onBankSelected(bank),
              ),
            ),

          Divider(color: AppColors.neutral25, height: 1),
          InkWell(
            onTap: _openBankSearch,
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 8.w),
              child: Row(
                children: [
                  Container(
                    width: 40.w,
                    height: 40.w,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.neutralWhite,
                      border: Border.all(
                        color: AppColors.neutral25,
                        width: 0.5,
                      ),
                    ),
                    child: Center(
                      child: SvgPicture.asset(
                        AppIcons.bankIcon,
                        width: 24.w,
                        height: 24.w,
                        colorFilter: const ColorFilter.mode(
                          AppColors.primaryDefault,
                          BlendMode.srcIn,
                        ),
                      ),
                    ),
                  ),
                  Gap(12.w),
                  Expanded(
                    child: Text(
                      'Search for other banks',
                      style: AppTypography.bodySmMedium.copyWith(
                        color: AppColors.neutral700,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.chevron_right,
                    size: 20.w,
                    color: AppColors.neutral300,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Beneficiaries / Recent card ──────────────────────────────────────────
  Widget _buildBeneficiariesCard(
    AsyncValue<List<BeneficiaryResponse>> beneficiariesAsync,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.neutralWhite,
        borderRadius: BorderRadius.all(AppRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(
              left: AppSpacing.xs.w,
              right: AppSpacing.xs.w,
              top: AppSpacing.xs.h,
            ),
            child: TabBar(
              controller: _tabController,
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              labelColor: AppColors.neutralDefault,
              unselectedLabelColor: AppColors.neutral300,
              indicatorColor: AppColors.primaryDefault,
              indicatorSize: TabBarIndicatorSize.label,
              labelStyle: AppTypography.bodySmRegular,
              unselectedLabelStyle: AppTypography.bodySmRegular,
              dividerColor: Colors.transparent,
              tabs: const [
                Tab(text: 'Recent'),
                Tab(text: 'Beneficiaries'),
              ],
            ),
          ),
          Gap(AppSpacing.xs.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.xs.w),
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
                        hintText: 'Search for a name or account number',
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
          Gap(AppSpacing.xs.h),
          SizedBox(
            height: 360.h,
            child: beneficiariesAsync.when(
              data: (beneficiaries) {
                final filtered = beneficiaries.where((b) {
                  if (_searchQuery.isEmpty) return true;
                  return b.accountName
                          .toLowerCase()
                          .contains(_searchQuery.toLowerCase()) ||
                      b.accountNumber.contains(_searchQuery);
                }).toList();

                final recent = List<BeneficiaryResponse>.from(filtered)
                  ..sort(
                    (a, b) => b.lastTransferDate.compareTo(a.lastTransferDate),
                  );

                final allBeneficiaries = List<BeneficiaryResponse>.from(filtered)
                  ..sort((a, b) => a.accountName.compareTo(b.accountName));

                return TabBarView(
                  controller: _tabController,
                  children: [
                    _buildBeneficiaryList(recent),
                    _buildBeneficiaryList(allBeneficiaries),
                  ],
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => Center(
                child: Text(
                  'Error loading contacts',
                  style: AppTypography.bodySmRegular.copyWith(
                    color: AppColors.neutral400,
                  ),
                ),
              ),
            ),
          ),
          Gap(AppSpacing.xs.h),
        ],
      ),
    );
  }

  Widget _buildBeneficiaryList(List<BeneficiaryResponse> list) {
    if (list.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(
              AppIcons.emptyBeneficiaries,
              width: 40.w,
              height: 40.w,
              colorFilter: const ColorFilter.mode(
                AppColors.neutral300,
                BlendMode.srcIn,
              ),
            ),
            Gap(10.h),
            SizedBox(
              width: 220.w,
              child: Text(
                'Your recent contacts will show up here for faster transfers next time.',
                textAlign: TextAlign.center,
                style: AppTypography.bodySmRegular.copyWith(
                  color: AppColors.neutral300,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.xs.w),
      itemCount: list.length,
      itemBuilder: (context, index) {
        final beneficiary = list[index];
        return InkWell(
          onTap: () => _onBeneficiarySelected(beneficiary),
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 12.h),
            child: Row(
              children: [
                Container(
                  width: 40.w,
                  height: 40.w,
                  decoration: BoxDecoration(
                    color: AppColors.primary50,
                    shape: BoxShape.circle,
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: beneficiary.avatarUrl != null
                      ? Image.network(
                          beneficiary.avatarUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Center(
                            child: Text(
                              beneficiary.accountName.isNotEmpty
                                  ? beneficiary.accountName[0].toUpperCase()
                                  : '?',
                              style: AppTypography.bodySmBold.copyWith(
                                color: AppColors.primaryDefault,
                              ),
                            ),
                          ),
                        )
                      : Center(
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
                Gap(12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        beneficiary.accountName,
                        style: AppTypography.bodySmMedium.copyWith(
                          color: AppColors.neutral700,
                        ),
                      ),
                      Gap(2.h),
                      Row(
                        children: [
                          Text(
                            beneficiary.accountNumber,
                            style: AppTypography.bodySmRegular.copyWith(
                              color: AppColors.neutral300,
                            ),
                          ),
                          Gap(4.w),
                          Container(
                            width: 4.w,
                            height: 4.w,
                            decoration: const BoxDecoration(
                              color: AppColors.neutral300,
                              shape: BoxShape.circle,
                            ),
                          ),
                          Gap(4.w),
                          Flexible(
                            child: Text(
                              beneficiary.bankName,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.bodySmRegular.copyWith(
                                color: AppColors.neutral300,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right,
                  size: 20.w,
                  color: AppColors.neutral300,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _LikelyBankRow extends StatelessWidget {
  final BankResponse bank;
  final VoidCallback onTap;

  const _LikelyBankRow({required this.bank, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final localIcon = BankIconHelper.getIconPath(bank.name);

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 8.w),
        child: Row(
          children: [
            Container(
              width: 40.w,
              height: 40.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.neutral25,
              ),
              clipBehavior: Clip.antiAlias,
              child: localIcon != null
                  ? Image.asset(
                      localIcon,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _fallbackIcon(),
                    )
                  : _fallbackIcon(),
            ),
            Gap(12.w),
            Expanded(
              child: Text(
                bank.name,
                style: AppTypography.bodySmMedium.copyWith(
                  color: AppColors.neutral700,
                ),
              ),
            ),
            Icon(Icons.chevron_right, size: 20.w, color: AppColors.neutral300),
          ],
        ),
      ),
    );
  }

  Widget _fallbackIcon() {
    return SvgPicture.asset(
      AppIcons.bankIcon,
      width: 40.w,
      height: 40.w,
      fit: BoxFit.cover,
    );
  }
}
