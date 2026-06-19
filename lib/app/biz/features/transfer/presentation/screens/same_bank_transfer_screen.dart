import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gap/gap.dart';

import '../../../../core/theme/colors.dart';
import '../../../../core/theme/icons.dart';
import '../../../../core/theme/radius.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/typography.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../data/models/responses/validate_account_response.dart';
import '../providers/transfer_provider.dart';
import '../widgets/transfer_type_sheet.dart';
import 'send_to_username_screen.dart';
import 'transfer_amount_screen.dart';

/// Same-Bank (Cashbridge) transfer entry point.
///
/// Two ways to reach a recipient, switchable from the tab at the top:
///   • Account number (default) — verify a 10-digit Cashbridge account via
///     name enquiry, then continue through the standard amount/confirm flow
///     (an internal `090634` transfer).
///   • Username — resolve an @username and send (see [UsernameTransferView]).
class SameBankTransferScreen extends StatefulWidget {
  const SameBankTransferScreen({super.key});

  @override
  State<SameBankTransferScreen> createState() => _SameBankTransferScreenState();
}

class _SameBankTransferScreenState extends State<SameBankTransferScreen> {
  int _tab = 0; // 0 = account number (default), 1 = username

  @override
  Widget build(BuildContext context) {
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
                    'Send to Cashbridge',
                    style: AppTypography.headingH7.copyWith(
                      color: AppColors.neutralDefault,
                    ),
                  ),
                ],
              ),
            ),

            Gap(AppSpacing.smd.h),

            // ── Account number / Username toggle ────────────────────────────
            Padding(
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.sm.w),
              child: _SegmentedTabs(
                index: _tab,
                labels: const ['Account number', 'Username'],
                onChanged: (i) => setState(() => _tab = i),
              ),
            ),

            Gap(AppSpacing.smd.h),

            // ── Body ────────────────────────────────────────────────────────
            // IndexedStack keeps both tabs alive so a half-filled form is not
            // lost when toggling.
            Expanded(
              child: IndexedStack(
                index: _tab,
                children: const [
                  _SameBankAccountView(),
                  UsernameTransferView(autofocus: false),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Pill toggle that reads like the tab bars elsewhere in the app.
class _SegmentedTabs extends StatelessWidget {
  const _SegmentedTabs({
    required this.index,
    required this.labels,
    required this.onChanged,
  });

  final int index;
  final List<String> labels;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppColors.neutralWhite,
        borderRadius: BorderRadius.all(AppRadius.md),
      ),
      child: Row(
        children: List.generate(labels.length, (i) {
          final selected = i == index;
          return Expanded(
            child: GestureDetector(
              onTap: () => onChanged(i),
              behavior: HitTestBehavior.opaque,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: EdgeInsets.symmetric(vertical: 10.h),
                decoration: BoxDecoration(
                  color: selected ? AppColors.primaryDefault : Colors.transparent,
                  borderRadius: BorderRadius.all(AppRadius.sm),
                ),
                child: Center(
                  child: Text(
                    labels[i],
                    style: AppTypography.bodySmMedium.copyWith(
                      color: selected
                          ? AppColors.neutralWhite
                          : AppColors.neutral500,
                    ),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

/// Account-number tab — verify a Cashbridge account, then continue to the
/// shared amount/confirm flow. The bank is locked to Cashbridge MFB so there
/// is no bank selection here.
class _SameBankAccountView extends ConsumerStatefulWidget {
  const _SameBankAccountView();

  @override
  ConsumerState<_SameBankAccountView> createState() =>
      _SameBankAccountViewState();
}

class _SameBankAccountViewState extends ConsumerState<_SameBankAccountView> {
  final TextEditingController _accountController = TextEditingController();
  final FocusNode _accountFocus = FocusNode();

  bool _isValidating = false;

  // The account that has already resolved successfully — guards against
  // acting on stale validation and prevents duplicate network calls.
  String? _validatedAccount;

  @override
  void initState() {
    super.initState();
    _accountController.addListener(_onAccountChanged);
  }

  @override
  void dispose() {
    _accountController.dispose();
    _accountFocus.dispose();
    super.dispose();
  }

  String get _account => _accountController.text.trim();

  void _onAccountChanged() {
    // Any edit invalidates a previous resolution.
    final notifier = ref.read(transferProvider.notifier);
    final state = ref.read(transferProvider);
    if (state.validatedAccount != null || state.error != null) {
      notifier.clearValidatedAccount();
    }
    _validatedAccount = null;

    setState(() {});

    if (_account.length == 10) {
      _validateAccount(_account);
    }
  }

  Future<void> _validateAccount(String accountNumber) async {
    if (_isValidating) return;
    if (_validatedAccount == accountNumber) return;

    FocusScope.of(context).unfocus();
    setState(() => _isValidating = true);
    final success = await ref
        .read(transferProvider.notifier)
        .validateAccount(accountNumber, kCashbridgeBankCode);
    if (!mounted) return;
    setState(() {
      _isValidating = false;
      _validatedAccount = success ? accountNumber : null;
    });
  }

  void _onContinue() {
    // Record the recipient account so the amount screen's self-transfer guard
    // can compare it against the user's own account.
    ref.read(transferProvider.notifier).updateAccountNumber(_account);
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
    final account = _account;
    final validated = transferState.validatedAccount;
    final hasError = !_isValidating && transferState.error != null;
    final canContinue = account.length == 10 &&
        !_isValidating &&
        validated != null &&
        _validatedAccount == account;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.sm.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildAccountCard(),
                Gap(AppSpacing.smd.h),
                _buildStatusCard(
                  validated: validated,
                  errorMessage: hasError ? transferState.error : null,
                ),
                Gap(AppSpacing.md.h),
              ],
            ),
          ),
        ),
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
    );
  }

  Widget _buildAccountCard() {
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
            'Cashbridge account number',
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
                      border: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      errorBorder: InputBorder.none,
                      focusedErrorBorder: InputBorder.none,
                      disabledBorder: InputBorder.none,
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
        ],
      ),
    );
  }

  Widget _buildStatusCard({
    required ValidateAccountResponse? validated,
    required String? errorMessage,
  }) {
    if (_isValidating) {
      return _statusShell(
        child: Row(
          children: [
            SizedBox(
              width: 16.w,
              height: 16.w,
              child: const CircularProgressIndicator(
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
        ),
      );
    }

    if (validated != null) {
      return Container(
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.sm.w,
          vertical: 12.h,
        ),
        decoration: BoxDecoration(
          color: AppColors.success50,
          borderRadius: BorderRadius.all(AppRadius.md),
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
                    'Cashbridge MFB • Account verified',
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
      return _statusShell(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 16.w,
              color: AppColors.error700,
            ),
            Gap(8.w),
            Expanded(
              child: Text(
                errorMessage,
                style: AppTypography.bodySmRegular.copyWith(
                  color: AppColors.error700,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return _statusShell(
      child: Row(
        children: [
          Icon(
            Icons.info_outline_rounded,
            size: 16.w,
            color: AppColors.neutral400,
          ),
          Gap(8.w),
          Expanded(
            child: Text(
              'Enter a 10-digit Cashbridge account number to verify.',
              style: AppTypography.bodyXsRegular.copyWith(
                color: AppColors.neutral600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusShell({required Widget child}) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.sm.w,
        vertical: 12.h,
      ),
      decoration: BoxDecoration(
        color: AppColors.neutralWhite,
        borderRadius: BorderRadius.all(AppRadius.md),
      ),
      child: child,
    );
  }
}
