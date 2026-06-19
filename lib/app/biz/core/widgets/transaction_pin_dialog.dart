import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gap/gap.dart';
import '../config/app_config.dart';
import '../services/biometric_service.dart';
import '../services/secure_storage_service.dart';
import '../theme/colors.dart';
import '../theme/icons.dart';
import '../theme/spacing.dart';
import '../theme/radius.dart';
import '../theme/typography.dart';
// Personal-app PIN reset screen lives outside this app. Business surfaces a
// snackbar pointing the user at support — replace with the real flow when
// the Business security settings screens land.

/// A unified PIN entry bottom sheet used across the entire app.
///
/// Usage:
/// ```dart
/// final pin = await TransactionPinDialog.show(context: context);
/// if (pin == null) return; // user cancelled
/// // use pin …
/// ```
class TransactionPinDialog extends StatefulWidget {
  final String title;
  final String subtitle;
  final Function(String pin) onPinEntered;
  final VoidCallback? onCancel;

  const TransactionPinDialog({
    super.key,
    this.title = 'Confirm Transaction',
    this.subtitle = 'Enter your PIN to confirm transaction',
    required this.onPinEntered,
    this.onCancel,
  });

  /// Convenience method that shows the dialog as a modal bottom sheet and
  /// returns the entered PIN (or `null` if the user cancelled).
  static Future<String?> show({
    required BuildContext context,
    String title = 'Confirm Transaction',
    String subtitle = 'Enter your PIN to confirm transaction',
  }) {
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => TransactionPinDialog(
        title: title,
        subtitle: subtitle,
        onPinEntered: (pin) => Navigator.of(context).pop(pin),
        onCancel: () => Navigator.of(context).pop(),
      ),
    );
  }

  @override
  State<TransactionPinDialog> createState() => _TransactionPinDialogState();
}

class _TransactionPinDialogState extends State<TransactionPinDialog> {
  static const int _pinLength = 4;
  final List<String> _digits = [];
  String? _errorText;

  final _bio = BiometricService();
  bool _biometricAvailable = false;

  @override
  void initState() {
    super.initState();
    _initBiometrics();
  }

  Future<void> _initBiometrics() async {
    final available = await _bio.isAvailable();
    final storage = SecureStorageService();
    final enabledStr = await storage.read(AppConfig.biometricLoginEnabledKey);
    final userEnabled = enabledStr == 'true';
    if (mounted) {
      setState(() => _biometricAvailable = available && userEnabled);
    }
  }

  // ── Key handler ──────────────────────────────────────────────────────────

  void _onKey(String key) {
    setState(() {
      _errorText = null;
      if (key == 'backspace') {
        if (_digits.isNotEmpty) {
          _digits.removeLast();
        }
      } else if (_digits.length < _pinLength) {
        _digits.add(key);
        if (_digits.length == _pinLength) {
          _submitPin();
        }
      }
    });
  }

  void _submitPin() {
    final pin = _digits.join();
    // Cache for biometric shortcut next time
    SecureStorageService().write(AppConfig.transactionPinKey, pin);
    widget.onPinEntered(pin);
  }

  // ── Biometrics ───────────────────────────────────────────────────────────

  Future<void> _onBiometricPressed() async {
    final biometricOk = await _bio.authenticate(
      reason: 'Authenticate to confirm your transaction',
    );
    if (!biometricOk || !mounted) return;

    final storedPin = await SecureStorageService().read(
      AppConfig.transactionPinKey,
    );
    if (storedPin != null && storedPin.length == _pinLength && mounted) {
      setState(() {
        _digits
          ..clear()
          ..addAll(storedPin.split(''));
      });
      _submitPin();
    } else if (mounted) {
      setState(() {
        _errorText = 'Please enter your PIN manually to enable biometrics.';
        _digits.clear();
      });
    }
  }

  // ── UI ───────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Drag handle ────────────────────────────────────────────
          Padding(
            padding: EdgeInsets.symmetric(vertical: 8.h),
            child: Center(
              child: Container(
                width: 37.w,
                height: 5.h,
                decoration: BoxDecoration(
                  color: AppColors.neutral300,
                  borderRadius: BorderRadius.all(AppRadius.circular),
                ),
              ),
            ),
          ),

          Gap(AppSpacing.xl.h),

          // ── Lock icon ──────────────────────────────────────────────
          Container(
            width: 80.w,
            height: 80.w,
            decoration: BoxDecoration(
              color: AppColors.primaryDefault,
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFD73911), width: 0.8),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withValues(alpha: 0.06),
                  blurRadius: 5.52,
                  spreadRadius: 7.2,
                ),
              ],
            ),
            child: Center(
              child: Container(
                width: 60.8.w,
                height: 60.8.w,
                decoration: BoxDecoration(
                  color: AppColors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF9F2022).withValues(alpha: 0.19),
                      blurRadius: 5.6,
                      spreadRadius: 1.6,
                      offset: const Offset(0, -1.6),
                    ),
                  ],
                ),
                child: Center(
                  child: Image.asset(
                    AppIcons.confirmPasscode,
                    width: 24.w,
                    height: 24.w,
                  ),
                ),
              ),
            ),
          ),

          Gap(AppSpacing.md.h),

          // ── Title & subtitle ───────────────────────────────────────
          Text(
            widget.title,
            style: AppTypography.clashDisplayH6.copyWith(
              color: AppColors.neutralDefault,
            ),
          ),
          Gap(4.h),
          Text(
            widget.subtitle,
            style: AppTypography.bodySmRegular.copyWith(
              color: AppColors.neutral800,
            ),
            textAlign: TextAlign.center,
          ),

          Gap(AppSpacing.lg.h),

          // ── PIN dots ───────────────────────────────────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(_pinLength, (index) {
              final filled = index < _digits.length;
              return Container(
                margin: EdgeInsets.symmetric(horizontal: 12.w),
                width: 44.w,
                height: 44.w,
                decoration: BoxDecoration(
                  color: filled
                      ? AppColors.primaryDefault.withValues(alpha: 0.1)
                      : AppColors.neutral25,
                  borderRadius: BorderRadius.all(AppRadius.md),
                  border: Border.all(
                    color: _errorText != null
                        ? AppColors.error700
                        : filled
                        ? AppColors.primaryDefault
                        : AppColors.neutral25,
                  ),
                ),
                child: filled
                    ? Center(
                        child: Container(
                          width: 10.w,
                          height: 10.w,
                          decoration: BoxDecoration(
                            color: AppColors.primaryDefault,
                            shape: BoxShape.circle,
                          ),
                        ),
                      )
                    : null,
              );
            }),
          ),

          // ── Error text ─────────────────────────────────────────────
          if (_errorText != null) ...[
            Gap(8.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.sm.w),
              child: Text(
                _errorText!,
                style: AppTypography.bodySmRegular.copyWith(
                  color: AppColors.error700,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],

          Gap(AppSpacing.sm.h),

          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Reset your transaction PIN from Profile → Security.',
                  ),
                ),
              );
            },
            child: Text(
              'Forgot PIN?',
              style: AppTypography.bodySmBold.copyWith(
                color: AppColors.primaryDefault,
              ),
            ),
          ),

          Gap(AppSpacing.sm.h),

          // ── Keypad ─────────────────────────────────────────────────
          _PinKeypad(
            onKey: _onKey,
            biometricAvailable: _biometricAvailable,
            onBiometric: _onBiometricPressed,
          ),

          SizedBox(height: MediaQuery.of(context).padding.bottom + 8.h),
        ],
      ),
    );
  }
}

// ── PIN Keypad ───────────────────────────────────────────────────────────────
class _PinKeypad extends StatelessWidget {
  final void Function(String) onKey;
  final bool biometricAvailable;
  final VoidCallback onBiometric;

  const _PinKeypad({
    required this.onKey,
    required this.biometricAvailable,
    required this.onBiometric,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.sm.w),
      child: Column(
        children: [
          _buildRow(context, ['1', '2', '3']),
          _buildRow(context, ['4', '5', '6']),
          _buildRow(context, ['7', '8', '9']),
          _buildRow(context, ['faceid', '0', 'backspace']),
        ],
      ),
    );
  }

  Widget _buildRow(BuildContext context, List<String> keys) {
    return Row(
      children: keys.map((key) {
        return Expanded(
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () {
                if (key == 'faceid') {
                  onBiometric();
                } else {
                  onKey(key);
                }
              },
              borderRadius: BorderRadius.circular(16.r),
              child: Container(
                height: 72.h,
                alignment: Alignment.center,
                child: _buildKeyContent(key),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildKeyContent(String key) {
    if (key == 'backspace') {
      return Icon(
        Icons.backspace_outlined,
        size: 22.w,
        color: AppColors.neutralDefault,
      );
    } else if (key == 'faceid') {
      if (!biometricAvailable) return const SizedBox.shrink();
      return SvgPicture.asset(AppIcons.faceId, width: 22.w, height: 22.w);
    } else {
      return Text(
        key,
        style: AppTypography.clashDisplayH5.copyWith(
          fontSize: 24.sp,
          color: AppColors.neutralDefault,
        ),
      );
    }
  }
}
