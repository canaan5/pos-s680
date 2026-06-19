import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gap/gap.dart';
import 'package:intl/intl.dart';

import 'package:kashpay_pos/app/biz/core/theme/colors.dart';
import 'package:kashpay_pos/app/biz/core/theme/icons.dart';
import 'package:kashpay_pos/app/biz/core/theme/radius.dart';
import 'package:kashpay_pos/app/biz/core/theme/spacing.dart';
import 'package:kashpay_pos/app/biz/core/theme/typography.dart';
import 'package:kashpay_pos/app/biz/core/widgets/primary_button.dart';
import 'package:kashpay_pos/app/biz/core/widgets/transaction_pin_dialog.dart';
import 'package:kashpay_pos/app/biz/features/payments/data/payments_service.dart';
import 'package:kashpay_pos/app/biz/features/payments/presentation/widgets/payment_success_page.dart';

/// Standalone Send-to-Username screen (own header + back button).
///
/// The reusable [UsernameTransferView] holds the actual flow so it can also be
/// embedded as a tab inside the Same-Bank transfer chooser.
class SendToUsernameScreen extends StatelessWidget {
  const SendToUsernameScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.neutral25,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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
                    'Send to username',
                    style: AppTypography.headingH7.copyWith(
                      color: AppColors.neutralDefault,
                    ),
                  ),
                ],
              ),
            ),
            Gap(AppSpacing.smd.h),
            const Expanded(child: UsernameTransferView()),
          ],
        ),
      ),
    );
  }
}

/// Send-to-Username flow body (no Scaffold / header), reusable in a tab.
///
/// Typing a username debounces a `/transfer/username/lookup` call; the resolved
/// card surfaces the recipient's full name + Cashbridge account number. Once an
/// amount is set the user confirms with their transaction PIN and the request
/// lands on `/transfer/username`, which routes through the same NIP pipeline as
/// bank transfers and writes a `business_transactions` row.
class UsernameTransferView extends ConsumerStatefulWidget {
  const UsernameTransferView({super.key, this.autofocus = true});

  /// Whether the username field grabs focus on first build. Disabled when the
  /// view is hosted in an offstage tab so it doesn't steal focus / pop the
  /// keyboard before the user switches to it.
  final bool autofocus;

  @override
  ConsumerState<UsernameTransferView> createState() =>
      _UsernameTransferViewState();
}

class _UsernameTransferViewState extends ConsumerState<UsernameTransferView> {
  final _usernameController = TextEditingController();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  final _usernameFocus = FocusNode();

  Timer? _debounce;
  bool _resolving = false;
  bool _submitting = false;
  String? _lookupError;
  _ResolvedUser? _resolved;
  String? _resolvedUsername;

  @override
  void initState() {
    super.initState();
    _usernameController.addListener(_onUsernameChanged);
    _amountController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _usernameController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    _usernameFocus.dispose();
    super.dispose();
  }

  String get _username => _usernameController.text.trim();
  double get _amount => double.tryParse(_amountController.text) ?? 0;

  bool get _canSubmit =>
      _resolved != null &&
      _resolvedUsername == _username &&
      _amount > 0 &&
      !_submitting;

  void _onUsernameChanged() {
    final value = _username;

    // Invalidate any prior resolution if the user has edited.
    if (_resolved != null || _lookupError != null) {
      setState(() {
        _resolved = null;
        _resolvedUsername = null;
        _lookupError = null;
      });
    }

    _debounce?.cancel();
    if (value.length < 3) return;

    _debounce = Timer(const Duration(milliseconds: 450), () {
      _lookup(value);
    });
  }

  Future<void> _lookup(String username) async {
    if (username != _username) return;
    setState(() {
      _resolving = true;
      _lookupError = null;
    });

    try {
      final res = await ref
          .read(paymentsServiceProvider)
          .lookupUsername(username);
      if (!mounted || username != _username) return;
      setState(() {
        _resolved = _ResolvedUser.fromJson(res);
        _resolvedUsername = username;
        _resolving = false;
      });
      _usernameFocus.unfocus();
    } on DioException catch (e) {
      if (!mounted || username != _username) return;
      setState(() {
        _resolved = null;
        _resolvedUsername = null;
        _resolving = false;
        _lookupError = _humanizeLookupError(e);
      });
    } catch (_) {
      if (!mounted || username != _username) return;
      setState(() {
        _resolved = null;
        _resolvedUsername = null;
        _resolving = false;
        _lookupError = 'Could not look up that username. Try again.';
      });
    }
  }

  String _humanizeLookupError(DioException e) {
    final status = e.response?.statusCode;
    if (status == 404) return 'No Cashbridge user with that username.';
    if (status == 400) return 'Username must be at least 3 characters.';
    return 'Lookup failed. Check your connection and try again.';
  }

  Future<void> _onContinue() async {
    if (!_canSubmit) return;

    final pin = await TransactionPinDialog.show(
      context: context,
      title: 'Confirm transfer',
      subtitle: 'Enter your PIN to send to @${_resolved!.username}',
    );
    if (pin == null || !mounted) return;

    setState(() => _submitting = true);
    try {
      final res = await ref.read(paymentsServiceProvider).sendToUsername(
            username: _resolved!.username,
            amount: _amount.toStringAsFixed(2),
            transactionPin: pin,
            narration: _noteController.text.trim().isEmpty
                ? null
                : _noteController.text.trim(),
          );
      if (!mounted) return;

      final formatter = NumberFormat.currency(
        locale: 'en_NG',
        symbol: '₦',
        decimalDigits: 2,
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => PaymentSuccessPage(
            title: 'Transfer successful',
            subtitle:
                '${formatter.format(_amount)} sent to ${_resolved!.fullName}',
            reference: (res['reference'] ?? res['id'] ?? '').toString(),
            details: {
              'Recipient': _resolved!.fullName,
              'Username': '@${_resolved!.username}',
              'Account number': _resolved!.accountNumber,
              'Amount': formatter.format(_amount),
              if (_noteController.text.trim().isNotEmpty)
                'Note': _noteController.text.trim(),
            },
          ),
        ),
      );
    } on DioException catch (e) {
      if (!mounted) return;
      setState(() => _submitting = false);
      _showError(_humanizeTransferError(e));
    } catch (_) {
      if (!mounted) return;
      setState(() => _submitting = false);
      _showError('Transfer failed. Please try again.');
    }
  }

  String _humanizeTransferError(DioException e) {
    final body = e.response?.data;
    if (body is Map) {
      final code = body['code']?.toString() ?? '';
      final msg = body['message']?.toString();
      if (code.contains('INSUFFICIENT_BALANCE')) {
        return 'Insufficient available balance';
      }
      if (code.contains('INVALID_PIN')) {
        return 'Incorrect PIN';
      }
      if (msg != null && msg.isNotEmpty) return msg;
    }
    return 'Transfer failed. Please try again.';
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: AppTypography.bodySmRegular),
        backgroundColor: AppColors.error600,
      ),
    );
  }

  void _clearUsername() {
    _usernameController.clear();
    _usernameFocus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.sm.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildUsernameCard(),
                Gap(AppSpacing.smd.h),
                if (_resolved != null) ...[
                  _buildResolvedCard(),
                  Gap(AppSpacing.smd.h),
                  _buildAmountCard(),
                  Gap(AppSpacing.smd.h),
                  _buildNoteCard(),
                ],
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
            label: 'Send',
            isLoading: _submitting,
            onPressed: _canSubmit ? _onContinue : null,
          ),
        ),
      ],
    );
  }

  Widget _buildUsernameCard() {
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
            'Cashbridge username',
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
                Text(
                  '@',
                  style: AppTypography.bodySmMedium.copyWith(
                    color: AppColors.neutral400,
                  ),
                ),
                Gap(4.w),
                Expanded(
                  child: TextField(
                    controller: _usernameController,
                    focusNode: _usernameFocus,
                    autofocus: widget.autofocus,
                    textCapitalization: TextCapitalization.none,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(
                        RegExp(r'[a-zA-Z0-9_.]'),
                      ),
                      LengthLimitingTextInputFormatter(50),
                    ],
                    decoration: InputDecoration(
                      hintText: 'username',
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
                      contentPadding: EdgeInsets.zero,
                    ),
                    style: AppTypography.bodySmMedium.copyWith(
                      color: AppColors.neutralDefault,
                    ),
                  ),
                ),
                if (_username.isNotEmpty)
                  GestureDetector(
                    onTap: _clearUsername,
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
          Padding(
            padding: EdgeInsets.only(top: AppSpacing.sm.h),
            child: _buildLookupStatus(),
          ),
        ],
      ),
    );
  }

  Widget _buildLookupStatus() {
    if (_resolving) {
      return Row(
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
            'Looking up…',
            style: AppTypography.bodySmRegular.copyWith(
              color: AppColors.neutral600,
            ),
          ),
        ],
      );
    }

    if (_lookupError != null) {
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
            child: Text(
              _lookupError!,
              style: AppTypography.bodySmRegular.copyWith(
                color: AppColors.error700,
              ),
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
            _username.length < 3
                ? 'Enter at least 3 characters to find a user.'
                : 'Searching…',
            style: AppTypography.bodyXsRegular.copyWith(
              color: AppColors.neutral600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildResolvedCard() {
    final user = _resolved!;
    return Container(
      padding: EdgeInsets.all(AppSpacing.sm.w),
      decoration: BoxDecoration(
        color: AppColors.neutralWhite,
        borderRadius: BorderRadius.all(AppRadius.md),
        border: Border.all(color: AppColors.success50, width: 1),
      ),
      child: Row(
        children: [
          Container(
            width: 44.w,
            height: 44.w,
            decoration: BoxDecoration(
              color: AppColors.primary50,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              user.fullName.isNotEmpty
                  ? user.fullName[0].toUpperCase()
                  : '?',
              style: AppTypography.bodySmBold.copyWith(
                color: AppColors.primaryDefault,
              ),
            ),
          ),
          Gap(12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.fullName,
                  style: AppTypography.bodySmMedium.copyWith(
                    color: AppColors.neutralDefault,
                  ),
                ),
                Gap(2.h),
                Text(
                  '@${user.username} • ${user.accountNumber}',
                  style: AppTypography.bodyXsRegular.copyWith(
                    color: AppColors.neutral400,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            Icons.check_circle_rounded,
            size: 18.w,
            color: AppColors.successDefault,
          ),
        ],
      ),
    );
  }

  Widget _buildAmountCard() {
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
            'Amount',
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
                Text(
                  '₦',
                  style: AppTypography.bodySmMedium.copyWith(
                    color: AppColors.neutral400,
                  ),
                ),
                Gap(4.w),
                Expanded(
                  child: TextField(
                    controller: _amountController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(
                        RegExp(r'^\d*\.?\d{0,2}'),
                      ),
                    ],
                    decoration: InputDecoration(
                      hintText: '0.00',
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
                      contentPadding: EdgeInsets.zero,
                    ),
                    style: AppTypography.bodySmMedium.copyWith(
                      color: AppColors.neutralDefault,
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

  Widget _buildNoteCard() {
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
            'Note (optional)',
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
            child: TextField(
              controller: _noteController,
              maxLength: 100,
              decoration: InputDecoration(
                hintText: 'What is this for?',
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
              style: AppTypography.bodySmRegular.copyWith(
                color: AppColors.neutralDefault,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ResolvedUser {
  final String username;
  final String fullName;
  final String accountNumber;

  _ResolvedUser({
    required this.username,
    required this.fullName,
    required this.accountNumber,
  });

  factory _ResolvedUser.fromJson(Map<String, dynamic> json) {
    return _ResolvedUser(
      username: (json['username'] ?? '').toString(),
      fullName: (json['full_name'] ?? '').toString(),
      accountNumber: (json['account_number'] ?? '').toString(),
    );
  }
}
