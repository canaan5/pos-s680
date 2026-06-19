import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';

import 'package:kashpay_pos/app/biz/core/services/receipt_printer.dart';
import 'package:kashpay_pos/app/biz/core/theme/colors.dart';
import 'package:kashpay_pos/app/biz/core/theme/typography.dart';
import 'package:kashpay_pos/app/biz/core/theme/spacing.dart';
import 'package:kashpay_pos/app/biz/core/theme/radius.dart';
import 'package:kashpay_pos/app/biz/core/theme/icons.dart';
import 'package:kashpay_pos/app/biz/features/home/presentation/widgets/transaction_models.dart';
import 'package:kashpay_pos/app/biz/core/widgets/app_page_header.dart';
import 'package:kashpay_pos/app/biz/core/utils/bank_icon_helper.dart';
import 'package:kashpay_pos/app/biz/core/utils/cable_tv_icon_helper.dart';
import 'package:kashpay_pos/app/biz/core/utils/network_icon_helper.dart';
import 'package:kashpay_pos/app/biz/features/cable_tv/presentation/pages/cable_tv_page.dart';
// Business uses its own support-ticket flow; we surface a snackbar instead
// of routing to a personal-app `CreateTicketPage` that lives outside this app.

class TransactionDetailsPage extends ConsumerStatefulWidget {
  final Transaction transaction;

  const TransactionDetailsPage({super.key, required this.transaction});

  @override
  ConsumerState<TransactionDetailsPage> createState() =>
      _TransactionDetailsPageState();
}

class _TransactionDetailsPageState extends ConsumerState<TransactionDetailsPage> {
  final ScreenshotController _screenshotController = ScreenshotController();
  bool _isSharing = false;

  Transaction get transaction => widget.transaction;

  /// Reprint this transaction on the terminal's thermal printer (reuses the
  /// native print-transaction channel via [printDeviceReceipt]).
  Future<void> _printReceipt() async {
    final raw = transaction.rawData;
    try {
      // Card cashouts print the full EMV/card receipt (card type, masked PAN,
      // STAN, RRN, auth code) via the native print-cashout channel — the generic
      // VAS/transfer template below would drop all of it.
      if (transaction.type == TransactionType.cashout) {
        final meta = raw?.metadata ?? const <String, dynamic>{};
        await printCashoutDeviceReceipt(
          ref,
          amount: transaction.amount,
          fee: double.tryParse(raw?.fee ?? '') ?? 0,
          status: raw?.status ?? 'successful',
          reference: raw?.reference ?? transaction.id,
          createdAt: (raw?.createdAt ?? transaction.date).toIso8601String(),
          stan: '${meta['stan'] ?? ''}',
          authCode: '${meta['auth_code'] ?? ''}',
          responseCode: '${meta['response_code'] ?? ''}',
          cardType: '${meta['card_type'] ?? ''}',
          pan: '${meta['card_pan'] ?? raw?.recipientAccount ?? ''}',
          cashoutId: transaction.id,
        );
        return;
      }
      await printDeviceReceipt(
        ref,
        serviceName: transaction.serviceName ?? transaction.title,
        status: raw?.status ?? 'Successful',
        reference: raw?.reference ?? transaction.id,
        amount: transaction.amount,
        createdAt: (raw?.createdAt ?? transaction.date).toIso8601String(),
        recipient: raw?.recipientName ?? transaction.subtitle,
        accountName: raw?.recipientName ?? '',
        bankName: raw?.recipientBankName ?? '',
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not print receipt: $e'),
            backgroundColor: AppColors.error600,
          ),
        );
      }
    }
  }

  Future<void> _shareReceipt() async {
    setState(() => _isSharing = true);
    try {
      final captureWidth = MediaQuery.of(context).size.width;
      final image = await _screenshotController.captureFromWidget(
        InheritedTheme.captureAll(
          context,
          MediaQuery(
            data: MediaQuery.of(context),
            child: Material(
              type: MaterialType.transparency,
              child: Container(
                width: captureWidth,
                color: AppColors.neutral15,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: AppSpacing.sm.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildAmountCard(),
                      SizedBox(height: AppSpacing.sm.h),
                      _buildParticipantCard(),
                      SizedBox(height: AppSpacing.sm.h),
                      _buildInfoCard(),
                      SizedBox(height: AppSpacing.sm.h),
                      _buildReferenceCard(),
                      SizedBox(height: AppSpacing.sm.h),
                      _buildPoweredByFooter(),
                      SizedBox(height: AppSpacing.sm.h),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        pixelRatio: 3.0,
        delay: const Duration(milliseconds: 100),
        context: context,
      );

      final directory = await getTemporaryDirectory();
      final imagePath = await File(
        '${directory.path}/receipt_${transaction.id}.png',
      ).create();
      await imagePath.writeAsBytes(image);

      if (!mounted) return;
      await Share.shareXFiles(
        [XFile(imagePath.path)],
        text: 'Transaction Receipt',
      );
    } catch (e) {
      debugPrint('Error sharing receipt: $e');
    } finally {
      if (mounted) setState(() => _isSharing = false);
    }
  }

  void _onRepeatTransaction() {
    switch (transaction.type) {
      case TransactionType.moneySent:
        Navigator.pushNamed(context, '/send-money');
        break;
      case TransactionType.airtimeTopup:
        Navigator.pushNamed(context, '/airtime');
        break;
      case TransactionType.dataPurchase:
        Navigator.pushNamed(context, '/data');
        break;
      case TransactionType.utilityBill:
        Navigator.pushNamed(context, '/electricity');
        break;
      case TransactionType.cableTvSubscription:
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const CableTVPage()),
        );
        break;
      case TransactionType.bettingFund:
        Navigator.pushNamed(context, '/betting');
        break;
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.neutral15,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.sm.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppPageHeader(
                title: 'Transaction Details',
                onBack: () => Navigator.pop(context),
                titleStyle: AppTypography.headingH5Bold.copyWith(
                  color: AppColors.labelPrimary,
                  fontSize: 18.sp,
                  letterSpacing: -0.48,
                ),
              ),
              // ── Screenshottable receipt area ─────────────────────────────
              Screenshot(
                controller: _screenshotController,
                child: ColoredBox(
                  color: AppColors.neutral15,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildAmountCard(),
                      SizedBox(height: AppSpacing.sm.h),
                      _buildParticipantCard(),
                      SizedBox(height: AppSpacing.sm.h),
                      if (transaction.type == TransactionType.utilityBill)
                        _buildTokenCard(),
                      if (transaction.type == TransactionType.utilityBill)
                        SizedBox(height: AppSpacing.sm.h),
                      _buildInfoCard(),
                      SizedBox(height: AppSpacing.sm.h),
                      _buildReferenceCard(),
                      SizedBox(height: AppSpacing.sm.h),
                      _buildBalanceCard(),
                    ],
                  ),
                ),
              ),
              SizedBox(height: AppSpacing.sm.h),
              _buildActionsCard(),
              SizedBox(height: AppSpacing.md.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAmountCard() {
    final rawAmount = NumberFormat.simpleCurrency(
      name: 'NGN',
    ).format(transaction.amount);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(AppSpacing.sm.r),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.all(AppRadius.sm),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                rawAmount,
                style: AppTypography.headingH5Bold.copyWith(
                  color: AppColors.neutralDefault,
                  fontSize: 24.sp,
                ),
              ),
              SizedBox(height: AppSpacing.xxxs.h),
              Text(
                DateFormat(
                  'MMMM d, yyyy \'at\' h:mma',
                ).format(transaction.date.toLocal()),
                style: AppTypography.bodyXsMedium.copyWith(
                  color: AppColors.neutral300,
                  fontSize: 12.sp,
                ),
              ),
            ],
          ),
          _buildIcon(),
        ],
      ),
    );
  }

  Widget _buildParticipantCard() {
    final raw = transaction.rawData;
    String topLabel = '';
    String? topValue;
    String? remark = raw?.description;

    switch (transaction.type) {
      case TransactionType.moneySent:
        topLabel = 'Sent to';
        topValue = raw?.recipientName ?? raw?.senderName;
        break;
      case TransactionType.moneyReceived:
        topLabel = 'Received from';
        topValue = raw?.senderName ?? raw?.recipientName;
        break;
      // Airtime & Data: recipient number is shown inside the info card — skip here
      case TransactionType.dataPurchase:
      case TransactionType.airtimeTopup:
        return const SizedBox.shrink();
      // Electricity: meter number is shown inside the info card — skip here
      case TransactionType.utilityBill:
        return const SizedBox.shrink();
      // Betting: customer ID is shown inside the info card — skip here
      case TransactionType.bettingFund:
        return const SizedBox.shrink();
      case TransactionType.cableTvSubscription:
        topLabel = 'Smartcard Number';
        topValue = raw?.recipientName;
        break;
      case TransactionType.loanReceived:
        topLabel = 'Provider';
        topValue = 'Cashbridge';
        break;
      case TransactionType.loanRepayment:
        topLabel = 'Provider';
        topValue = 'Cashbridge';
        break;
      case TransactionType.cashout:
        // recipientName is the card label, e.g. "VERVE 5078******5568".
        topLabel = 'Card';
        topValue = raw?.recipientName;
        // description is just "Card Cashout" — the card type/PAN/STAN/RRN live
        // in the info card below, so skip the redundant remark line.
        remark = null;
        break;
      default:
        break;
    }

    if (topValue == null || topValue.isEmpty) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(AppSpacing.sm.r),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.all(AppRadius.sm),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildDetailColumn(topLabel, topValue),
          if (remark != null && remark.isNotEmpty) ...[
            SizedBox(height: AppSpacing.sm.h),
            _buildDetailColumn('Remark', remark),
          ],
        ],
      ),
    );
  }

  Widget _buildDetailColumn(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.bodyXsRegular.copyWith(
            color: AppColors.neutral100,
            fontSize: 12.sp,
          ),
        ),
        Text(
          value,
          style: AppTypography.bodySmMedium.copyWith(
            color: AppColors.iconOnSurface,
            fontSize: 14.sp,
          ),
        ),
      ],
    );
  }

  Widget _buildInfoCard() {
    final raw = transaction.rawData;
    List<Widget> rows = [];

    void addRow(String label, String? value, {bool isStatus = false}) {
      if ((value != null && value.isNotEmpty) || isStatus) {
        if (rows.isNotEmpty) {
          rows.add(
            Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.xs.h),
              child: const Divider(
                height: 1,
                color: AppColors.neutral15,
                thickness: 1,
              ),
            ),
          );
        }
        rows.add(_buildDetailRow(label, value ?? '', isStatus: isStatus));
      }
    }

    switch (transaction.type) {
      case TransactionType.moneySent:
        addRow('Account Number', raw?.recipientAccount);
        addRow('Bank', raw?.recipientBankName);
        break;
      case TransactionType.moneyReceived:
        addRow('Account Number', raw?.senderAccount);
        break;
      case TransactionType.airtimeTopup:
        // Phone number comes from recipientAccount or recipientName
        final airtimePhone = (raw?.recipientAccount?.isNotEmpty == true)
            ? raw!.recipientAccount
            : raw?.recipientName;
        addRow('Recipient Number', airtimePhone);
        break;
      case TransactionType.dataPurchase:
        final dataPhone = (raw?.recipientAccount?.isNotEmpty == true)
            ? raw!.recipientAccount
            : raw?.recipientName;
        addRow('Recipient Number', dataPhone);
        addRow('Data Bundle', raw?.description);
        break;
      case TransactionType.utilityBill:
        // Meter number from recipientAccount
        final meterNum = (raw?.recipientAccount?.isNotEmpty == true)
            ? raw!.recipientAccount
            : raw?.recipientName;
        addRow('Meter Number', meterNum);
        // Meter type from metadata: vend_type (PREPAID / POSTPAID)
        final meta = raw?.metadata;
        final vendType = meta?['vend_type'] as String?;
        if (vendType != null && vendType.isNotEmpty) {
          final label =
              vendType[0].toUpperCase() + vendType.substring(1).toLowerCase();
          addRow('Meter Type', label);
        }
        // Units purchased from metadata
        final units = meta?['units'] as String?;
        if (units != null && units.isNotEmpty) {
          addRow('Units Purchased', '$units kwh');
        }
        break;
      case TransactionType.bettingFund:
        // Betting account / customer ID stored in recipientAccount
        final bettingId = (raw?.recipientAccount?.isNotEmpty == true)
            ? raw!.recipientAccount
            : raw?.recipientName;
        addRow('Betting Account ID', bettingId);
        // Provider stored in serviceName via counterpartyName
        if (transaction.serviceName?.isNotEmpty == true) {
          addRow('Provider', transaction.serviceName!);
        }
        break;
      case TransactionType.cashout:
        // Card detail for a POS cashout lives under metadata on the /history row.
        final meta = raw?.metadata;
        addRow('Card Type', meta?['card_type'] as String?);
        addRow(
          'Card Number',
          (meta?['card_pan'] as String?) ?? raw?.recipientAccount,
        );
        addRow('STAN', meta?['stan'] as String?);
        addRow('RRN', meta?['rrn'] as String?);
        addRow('Auth Code', meta?['auth_code'] as String?);
        addRow('Response Code', meta?['response_code'] as String?);
        break;
      default:
        break;
    }

    String typeValue = '';
    switch (transaction.type) {
      case TransactionType.moneySent:
        typeValue = 'Outbound';
        break;
      case TransactionType.moneyReceived:
        typeValue = 'Deposit';
        break;
      case TransactionType.dataPurchase:
        typeValue = 'Data Purchase';
        break;
      case TransactionType.airtimeTopup:
        typeValue = 'Airtime Topup';
        break;
      case TransactionType.utilityBill:
        typeValue = 'Electricity Purchase';
        break;
      case TransactionType.cableTvSubscription:
        typeValue = 'Cable TV Subscription';
        break;
      case TransactionType.loanReceived:
        typeValue = 'Loan Received';
        break;
      case TransactionType.loanRepayment:
        typeValue = 'Loan Repayment';
        break;
      case TransactionType.bettingFund:
        typeValue = 'Betting';
        break;
      case TransactionType.cashout:
        typeValue = 'Cashout';
        break;
      default:
        typeValue = 'Transaction';
        break;
    }
    addRow('Transaction Type', typeValue);

    if (transaction.type != TransactionType.moneyReceived && raw?.fee != null) {
      final double feeAmount = double.tryParse(raw!.fee!) ?? 0.0;
      if (feeAmount > 0) {
        final formatCurrency = NumberFormat.simpleCurrency(name: 'NGN');
        addRow('Fee', formatCurrency.format(feeAmount));
      }
    }

    String displayStatus = raw?.status ?? 'Successful';
    if (displayStatus.toLowerCase() == 'success') {
      displayStatus = 'Successful';
    }
    addRow('Status', displayStatus, isStatus: true);

    if (rows.isEmpty) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(AppSpacing.sm.r),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.all(AppRadius.sm),
      ),
      child: Column(children: rows),
    );
  }

  Widget _buildReferenceCard() {
    return GestureDetector(
      onTap: () {
        Clipboard.setData(
          ClipboardData(text: transaction.rawData?.reference ?? transaction.id),
        );
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Reference copied to clipboard'),
            duration: Duration(seconds: 2),
          ),
        );
      },
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(AppSpacing.sm.r),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.all(AppRadius.sm),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              'Reference',
              style: AppTypography.bodyXsRegular.copyWith(
                color: AppColors.neutral100,
                fontSize: 12.sp,
              ),
            ),
            Flexible(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Flexible(
                    child: Text(
                      transaction.rawData?.reference ?? transaction.id,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodyXsMedium.copyWith(
                        color: AppColors.iconOnSurface,
                        fontSize: 12.sp,
                      ),
                    ),
                  ),
                  SizedBox(width: AppSpacing.xxxs.w),
                  SvgPicture.asset(
                    AppIcons.copy,
                    width: 16.r,
                    height: 16.r,
                    colorFilter: const ColorFilter.mode(
                      AppColors.primaryDefault,
                      BlendMode.srcIn,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBalanceCard() {
    final raw = transaction.rawData;
    final balanceBefore = raw?.balanceBefore;
    final balanceAfter = raw?.balanceAfter;
    final isPending = (raw?.status ?? '').toLowerCase() == 'pending';

    // Don't show balance card when pending (not yet settled)
    if (isPending || (balanceBefore == null && balanceAfter == null)) {
      return const SizedBox.shrink();
    }

    final formatCurrency = NumberFormat.simpleCurrency(name: 'NGN');

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(AppSpacing.sm.r),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.all(AppRadius.sm),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                'Balance Before',
                style: AppTypography.bodyXsRegular.copyWith(
                  color: AppColors.neutral100,
                  fontSize: 12.sp,
                ),
              ),
              Text(
                balanceBefore != null
                    ? formatCurrency.format(
                        double.tryParse(balanceBefore) ?? 0.0,
                      )
                    : '-',
                style: AppTypography.bodyXsMedium.copyWith(
                  color: AppColors.iconOnSurface,
                  fontSize: 12.sp,
                ),
              ),
            ],
          ),
          Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.xs.h),
            child: const Divider(
              height: 1,
              color: AppColors.neutral15,
              thickness: 1,
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                'Balance After',
                style: AppTypography.bodyXsRegular.copyWith(
                  color: AppColors.neutral100,
                  fontSize: 12.sp,
                ),
              ),
              Text(
                balanceAfter != null
                    ? formatCurrency.format(
                        double.tryParse(balanceAfter) ?? 0.0,
                      )
                    : '-',
                style: AppTypography.bodyXsMedium.copyWith(
                  color: AppColors.iconOnSurface,
                  fontSize: 12.sp,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Token card — shown only for prepaid electricity when a token is available.
  Widget _buildTokenCard() {
    final meta = transaction.rawData?.metadata;
    final token = meta?['token'] as String?;
    if (token == null || token.isEmpty) return const SizedBox.shrink();

    return GestureDetector(
      onTap: () {
        Clipboard.setData(ClipboardData(text: token));
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Token copied to clipboard'),
            duration: Duration(seconds: 2),
          ),
        );
      },
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(AppSpacing.sm.r),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.all(AppRadius.sm),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Token',
              style: AppTypography.bodyXsRegular.copyWith(
                color: AppColors.neutral100,
                fontSize: 12.sp,
              ),
            ),
            Flexible(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Flexible(
                    child: Text(
                      token,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodyXsMedium.copyWith(
                        color: AppColors.iconOnSurface,
                        fontSize: 12.sp,
                      ),
                    ),
                  ),
                  SizedBox(width: AppSpacing.xxxs.w),
                  SvgPicture.asset(
                    AppIcons.copy,
                    width: 16.r,
                    height: 16.r,
                    colorFilter: const ColorFilter.mode(
                      AppColors.primaryDefault,
                      BlendMode.srcIn,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionsCard() {
    final isPending =
        (transaction.rawData?.status ?? '').toLowerCase() == 'pending';
    // Only allow repeat action when the transaction has successfully completed.
    // Cashouts can't be "repeated" from history (no originating form), so they
    // skip the action to avoid a dead button.
    final bool canRepeat = !isPending &&
        transaction.type != TransactionType.moneyReceived &&
        transaction.type != TransactionType.cashout;
    final String repeatLabel = (transaction.type == TransactionType.moneySent)
        ? 'Transfer Again'
        : 'Purchase Again';

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(AppSpacing.sm.r),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.all(AppRadius.sm),
      ),
      child: Column(
        children: [
          _buildActionRow(
            AppIcons.shareReceipt,
            _isSharing ? 'Generating...' : 'Share Receipt',
            _isSharing ? null : _shareReceipt,
          ),
          Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.sm.h),
            child: const Divider(
              height: 1,
              color: AppColors.neutral15,
              thickness: 1,
            ),
          ),
          // Thermal-print the receipt on the terminal printer.
          _buildActionRow(AppIcons.receipt, 'Print Receipt', _printReceipt),
          if (canRepeat) ...[
            Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.sm.h),
              child: const Divider(
                height: 1,
                color: AppColors.neutral15,
                thickness: 1,
              ),
            ),
            _buildActionRow(
              AppIcons.transferAgain,
              repeatLabel,
              _onRepeatTransaction,
            ),
          ],
          Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.sm.h),
            child: const Divider(
              height: 1,
              color: AppColors.neutral15,
              thickness: 1,
            ),
          ),
          _buildActionRow(AppIcons.messageQuestion, 'Get Help', () {
            final txnRef = transaction.rawData?.reference ?? transaction.id;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Contact support and reference $txnRef.',
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildActionRow(String iconPath, String label, VoidCallback? onTap) {
    return InkWell(
      onTap: onTap,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              SvgPicture.asset(
                iconPath,
                width: 24.r,
                height: 24.r,
                colorFilter: ColorFilter.mode(
                  onTap != null
                      ? AppColors.primaryDefault
                      : AppColors.neutral300,
                  BlendMode.srcIn,
                ),
              ),
              SizedBox(width: AppSpacing.xxs.w),
              Text(
                label,
                style: AppTypography.bodySmRegular.copyWith(
                  color: onTap != null
                      ? AppColors.iconOnSurface
                      : AppColors.neutral300,
                  fontSize: 14.sp,
                ),
              ),
            ],
          ),
          SvgPicture.asset(
            AppIcons.arrowRightLinear,
            width: 12.r,
            height: 12.r,
            colorFilter: const ColorFilter.mode(
              AppColors.neutralDefault,
              BlendMode.srcIn,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {bool isStatus = false}) {
    Widget valueWidget;

    if (isStatus) {
      Color bgColor = AppColors.success50;
      Color textColor = AppColors.success700;
      String statusText = _capitalize(value);

      if (value.toLowerCase() == 'pending') {
        bgColor = AppColors.warning50;
        textColor = AppColors.warningDefault;
      } else if (value.toLowerCase() == 'failed') {
        bgColor = AppColors.error50;
        textColor = AppColors.error600;
      }

      valueWidget = Container(
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.xs.w,
          vertical: 4.h,
        ),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.all(Radius.circular(32.r)),
        ),
        child: Text(
          statusText,
          style: AppTypography.bodyXsMedium.copyWith(
            color: textColor,
            fontSize: 10.sp,
          ),
        ),
      );
    } else {
      valueWidget = Text(
        value,
        textAlign: TextAlign.right,
        style: AppTypography.bodyXsMedium.copyWith(
          color: AppColors.iconOnSurface,
          fontSize: 12.sp,
        ),
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          label,
          style: AppTypography.bodyXsRegular.copyWith(
            color: AppColors.neutral100,
            fontSize: 12.sp,
          ),
        ),
        SizedBox(width: AppSpacing.sm.w),
        isStatus ? valueWidget : Expanded(child: valueWidget),
      ],
    );
  }

  String _capitalize(String s) =>
      s.isNotEmpty ? '${s[0].toUpperCase()}${s.substring(1)}' : s;

  /// Builds the 36×36 service logo badge that matches the Figma design:
  ///  - Outer tinted ring (36px circle)
  ///  - Inner logo circle (30px) — bank / telco / cable provider image
  ///  - Small arrow badge (10px) in bottom-right corner indicating credit/debit
  Widget _buildIcon() {
    return SizedBox(
      width: 36.r,
      height: 36.r,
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

    // ── Bank transfer (Money Sent / Money Received / Loan Received) ──────────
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

      return Container(
        width: 36.r,
        height: 36.r,
        decoration: BoxDecoration(shape: BoxShape.circle, color: outerColor),
        child: Center(
          child: Container(
            width: 30.r,
            height: 30.r,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: type == TransactionType.moneySent
                  ? AppColors.primaryDefault
                  : AppColors.white,
            ),
            clipBehavior: Clip.hardEdge,
            child: iconPath != null
                ? (iconPath.endsWith('.svg')
                      ? SvgPicture.asset(iconPath, fit: BoxFit.cover)
                      : Image.asset(iconPath, fit: BoxFit.cover))
                : _bankFallbackIcon(),
          ),
        ),
      );
    }

    // ── Airtime & Data (Telco logo) ──────────────────────────────────────────
    if (type == TransactionType.airtimeTopup ||
        type == TransactionType.dataPurchase) {
      final info = NetworkIconHelper.getIconInfo(serviceName);
      final outerColor =
          info?.bgColor ?? AppColors.successDefault.withValues(alpha: 0.1);
      final brandColor = info?.brandColor ?? AppColors.successDefault;
      final assetPath = info?.assetPath;

      return Container(
        width: 36.r,
        height: 36.r,
        decoration: BoxDecoration(shape: BoxShape.circle, color: outerColor),
        child: Center(
          child: Container(
            width: 30.r,
            height: 30.r,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: brandColor,
            ),
            clipBehavior: Clip.hardEdge,
            child: assetPath != null
                ? (assetPath.endsWith('.svg')
                      ? SvgPicture.asset(assetPath, fit: BoxFit.cover)
                      : Image.asset(assetPath, fit: BoxFit.cover))
                : const SizedBox.shrink(),
          ),
        ),
      );
    }

    // ── Cable TV (Provider logo) ─────────────────────────────────────────────
    if (type == TransactionType.cableTvSubscription) {
      final info = CableTvIconHelper.getIconInfo(serviceName);
      final outerColor =
          info?.bgColor ?? AppColors.infoDefault.withValues(alpha: 0.2);
      final brandColor = info?.brandColor ?? AppColors.infoDefault;
      final assetPath = info?.assetPath;

      return Container(
        width: 36.r,
        height: 36.r,
        decoration: BoxDecoration(shape: BoxShape.circle, color: outerColor),
        child: Center(
          child: Container(
            width: 30.r,
            height: 30.r,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: brandColor,
            ),
            clipBehavior: Clip.hardEdge,
            child: assetPath != null
                ? (assetPath.endsWith('.svg')
                      ? SvgPicture.asset(assetPath, fit: BoxFit.cover)
                      : Image.asset(assetPath, fit: BoxFit.cover))
                : const SizedBox.shrink(),
          ),
        ),
      );
    }

    // ── Card cashout (POS) ───────────────────────────────────────────────────
    if (type == TransactionType.cashout) {
      return Container(
        width: 36.r,
        height: 36.r,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.infoDefault.withValues(alpha: 0.2),
        ),
        child: Center(
          child: Container(
            width: 30.r,
            height: 30.r,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.infoDefault,
            ),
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
          ),
        ),
      );
    }

    // ── Electricity / Utility bill ───────────────────────────────────────────
    return Container(
      width: 36.r,
      height: 36.r,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.warningDefault.withValues(alpha: 0.1),
      ),
      child: Center(
        child: SvgPicture.asset(
          AppIcons.electricity,
          width: 20.r,
          height: 20.r,
        ),
      ),
    );
  }

  /// Small 10px arrow badge that sits in the bottom-right corner.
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

  /// A generic bank icon rendered when no logo asset is found.
  Widget _bankFallbackIcon() {
    return Center(
      child: SvgPicture.asset(
        AppIcons.bankIcon,
        width: 18.r,
        height: 18.r,
        colorFilter: const ColorFilter.mode(
          AppColors.neutral200,
          BlendMode.srcIn,
        ),
      ),
    );
  }

  /// "Powered by <Cashbridge logo>" footer shown at the bottom of the receipt.
  Widget _buildPoweredByFooter() {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: AppSpacing.xs.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'Powered by ',
            style: AppTypography.bodyXsRegular.copyWith(
              color: AppColors.neutral300,
              fontSize: 11.sp,
            ),
          ),
          Image.asset(
            'assets/images/logo_full.webp',
            height: 16.r,
            fit: BoxFit.contain,
          ),
        ],
      ),
    );
  }
}
