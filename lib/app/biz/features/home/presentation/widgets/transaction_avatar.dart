import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:kashpay_pos/app/biz/core/theme/colors.dart';
import 'package:kashpay_pos/app/biz/core/theme/icons.dart';
import 'package:kashpay_pos/app/biz/core/utils/bank_icon_helper.dart';
import 'package:kashpay_pos/app/biz/core/utils/cable_tv_icon_helper.dart';
import 'package:kashpay_pos/app/biz/core/utils/network_icon_helper.dart';
import 'package:kashpay_pos/app/biz/features/home/presentation/widgets/transaction_models.dart';

/// The 36px circular logo badge with a small directional arrow, used in the
/// transaction history list and the home recent-transactions card. Mirrors the
/// badge the details page renders so a row's avatar is identical wherever it
/// appears — bank logo for transfers, telco/cable/utility branding for bills.
class TransactionAvatar extends StatelessWidget {
  final Transaction transaction;
  final double size;

  const TransactionAvatar({
    super.key,
    required this.transaction,
    this.size = 36,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size.r,
      height: size.r,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          _buildLogoBadge(),
          Positioned(right: 0, bottom: 0, child: _buildArrowBadge()),
        ],
      ),
    );
  }

  Widget _buildLogoBadge() {
    final type = transaction.type;
    final serviceName = transaction.serviceName ?? '';

    // ── Bank transfer / loan (Money Sent / Received / Loan) ──────────────────
    if (type == TransactionType.moneyReceived ||
        type == TransactionType.moneySent ||
        type == TransactionType.loanReceived ||
        type == TransactionType.loanRepayment) {
      final iconPath = BankIconHelper.getIconPath(serviceName);
      final outerColor = type == TransactionType.moneySent
          ? AppColors.primaryDefault.withValues(alpha: 0.2)
          : type == TransactionType.loanReceived
              ? AppColors.primaryDefault.withValues(alpha: 0.35)
              : AppColors.warningDefault.withValues(alpha: 0.2);

      return _badge(
        outerColor: outerColor,
        innerColor: type == TransactionType.moneySent
            ? AppColors.primaryDefault
            : AppColors.white,
        child: iconPath != null
            ? _asset(iconPath)
            : Center(
                child: SvgPicture.asset(
                  AppIcons.bankIcon,
                  width: 18.r,
                  height: 18.r,
                  colorFilter: const ColorFilter.mode(
                    AppColors.neutral200,
                    BlendMode.srcIn,
                  ),
                ),
              ),
      );
    }

    // ── Card cashout (POS) ───────────────────────────────────────────────────
    if (type == TransactionType.cashout) {
      return _badge(
        outerColor: AppColors.infoDefault.withValues(alpha: 0.2),
        innerColor: AppColors.infoDefault,
        child: Center(
          child: SvgPicture.asset(
            AppIcons.cardPosBold,
            width: 18.r,
            height: 18.r,
            colorFilter: const ColorFilter.mode(
              AppColors.white,
              BlendMode.srcIn,
            ),
          ),
        ),
      );
    }

    // ── Airtime & Data (telco logo) ──────────────────────────────────────────
    if (type == TransactionType.airtimeTopup ||
        type == TransactionType.dataPurchase) {
      final info = NetworkIconHelper.getIconInfo(serviceName);
      return _badge(
        outerColor:
            info?.bgColor ?? AppColors.successDefault.withValues(alpha: 0.1),
        innerColor: info?.brandColor ?? AppColors.successDefault,
        // No recognised telco → a plain white glyph rather than a blank disc.
        child: info?.assetPath != null
            ? _asset(info!.assetPath)
            : Center(
                child: SvgPicture.asset(
                  type == TransactionType.dataPurchase
                      ? AppIcons.wifiSquare
                      : AppIcons.smartphone,
                  width: 18.r,
                  height: 18.r,
                  colorFilter: const ColorFilter.mode(
                    AppColors.white,
                    BlendMode.srcIn,
                  ),
                ),
              ),
      );
    }

    // ── Cable TV (provider logo) ─────────────────────────────────────────────
    if (type == TransactionType.cableTvSubscription) {
      final info = CableTvIconHelper.getIconInfo(serviceName);
      return _badge(
        outerColor:
            info?.bgColor ?? AppColors.infoDefault.withValues(alpha: 0.2),
        innerColor: info?.brandColor ?? AppColors.infoDefault,
        // No recognised provider → a plain white TV glyph rather than a blank disc.
        child: info?.assetPath != null
            ? _asset(info!.assetPath)
            : Center(
                child: SvgPicture.asset(
                  AppIcons.monitorRecorder,
                  width: 18.r,
                  height: 18.r,
                  colorFilter: const ColorFilter.mode(
                    AppColors.white,
                    BlendMode.srcIn,
                  ),
                ),
              ),
      );
    }

    // ── Everything else (utility / savings / generic) ───────────────────────
    return Container(
      width: size.r,
      height: size.r,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.warningDefault.withValues(alpha: 0.1),
      ),
      child: Center(
        child: SvgPicture.asset(
          transaction.iconPath ?? AppIcons.electricity,
          width: 20.r,
          height: 20.r,
        ),
      ),
    );
  }

  Widget _badge({
    required Color outerColor,
    required Color innerColor,
    required Widget child,
  }) {
    return Container(
      width: size.r,
      height: size.r,
      decoration: BoxDecoration(shape: BoxShape.circle, color: outerColor),
      child: Center(
        child: Container(
          width: (size - 6).r,
          height: (size - 6).r,
          decoration: BoxDecoration(shape: BoxShape.circle, color: innerColor),
          clipBehavior: Clip.hardEdge,
          child: child,
        ),
      ),
    );
  }

  Widget _asset(String path) => path.endsWith('.svg')
      ? SvgPicture.asset(path, fit: BoxFit.cover)
      : Image.asset(path, fit: BoxFit.cover);

  Widget _buildArrowBadge() {
    final isCredit = transaction.isCredit;
    return Container(
      width: 13.r,
      height: 13.r,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.white,
      ),
      child: Center(
        child: SvgPicture.asset(
          isCredit ? AppIcons.inIcon : AppIcons.outIcon,
          width: 13.r,
          height: 13.r,
        ),
      ),
    );
  }
}
