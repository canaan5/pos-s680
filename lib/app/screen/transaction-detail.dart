import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gap/gap.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:kashpay_pos/app/model/transaction.dart';
import 'package:kashpay_pos/app/provider/app.dart';
import 'package:kashpay_pos/app/provider/loading.dart';
import 'package:kashpay_pos/app/provider/user.dart';
import 'package:kashpay_pos/app/contract/i_user_facade.dart';
import 'package:kashpay_pos/app/utils/app-dialog.dart';
import 'package:kashpay_pos/app/di/service_locator.dart';
import 'package:toastification/toastification.dart';
import 'package:kashpay_pos/app/utils/app-colors.dart';
import 'package:kashpay_pos/app/utils/app.dart';
import 'package:kashpay_pos/app/utils/asset.dart';
import 'package:kashpay_pos/app/utils/printUtil.dart';
import 'package:kashpay_pos/app/utils/utils.dart';
import 'package:kashpay_pos/app/widget/app-nav-bar.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:simple_shadow/simple_shadow.dart';


class TransactionDetail extends ConsumerStatefulWidget {
  const TransactionDetail({super.key, required this.transaction, this.autoPrint = false});

  final TransactionModel transaction;
  final bool autoPrint;

  @override
  TransactionDetailState createState() => TransactionDetailState();
}

class TransactionDetailState extends ConsumerState<TransactionDetail> {

  final cFormatter = NumberFormat.simpleCurrency(name: 'NGN', decimalDigits: 2);
  Widget detailsWidget = const SizedBox.shrink();
  late TransactionModel currentTransaction;

  @override
  void initState() {
    super.initState();
    currentTransaction = widget.transaction;

    // Auto-print if requested (for cashout transactions)
    if (widget.autoPrint) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _printReceipt();
      });
    }
  }

  Future<void> _printReceipt() async {
    var user = ref.read(userProvider);
    var transaction = currentTransaction;
    var prefs = await SharedPreferences.getInstance();
    var tid = prefs.get('tid');

    try {
      if (currentTransaction.service.slug == 'cashoutwithdrawal') {
        await UserProvider.methodChannel.invokeMethod('print-cashout', PrintUtil.cashoutPrintData(user, transaction));
      } else {
        await UserProvider.methodChannel.invokeMethod('print-transaction', PrintUtil.transactionPrintData(user, transaction, tid.toString()));
      }
    } catch (e) {
      print('Error printing receipt: $e');
    }
  }

  Future<void> _requeryTransaction() async {
    ref.read(loadingProvider.notifier).show(context, "Re-querying transaction...");

    try {
      final result = await getIt<IUserFacade>().requeryTransaction(reference: currentTransaction.reference);

      result.fold(
        (failure) {
          ref.read(loadingProvider.notifier).hide(context);
          failure.map(
            serverError: (e) {
              AppDialog.showToast(context, ToastificationType.error, e.message);
            },
            apiFailure: (e) {
              AppDialog.showToast(context, ToastificationType.error, e.message!);
            }
          );
        },
        (updatedTransaction) {
          ref.read(loadingProvider.notifier).hide(context);

          // Update the current transaction with the new status
          setState(() {
            currentTransaction = currentTransaction.copyWith(
              status: updatedTransaction.status,
              responseCode: updatedTransaction.responseCode,
              responseMsg: updatedTransaction.responseMsg,
            );
          });

          // Show success message
          AppDialog.showToast(
            context,
            ToastificationType.success,
            "Transaction status updated: ${updatedTransaction.status}"
          );
        }
      );
    } catch (e) {
      ref.read(loadingProvider.notifier).hide(context);
      AppDialog.showToast(context, ToastificationType.error, "Failed to requery transaction: $e");
    }
  }

  @override
  Widget build(BuildContext context) {

    final app = ref.read(appProvider.notifier);

    if ( app.isDark() ) {
      AppUtil.setBarColor(colorType: 'dark');
    }
    else {
      AppUtil.setBarColor(colorType: 'light');
    }

    detailsWidget = SimpleShadow(
      opacity: 0.02,
      color: app.isDark() ? bgColour : darkColor,
      offset: const Offset(1, 1),
      sigma: 5,
      child: Container(
        width: 100.w,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        margin: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: app.isDark() ? darkColor[9] : Colors.white,
          borderRadius: BorderRadius.circular(24),
        ),
        child: ListView(
          shrinkWrap: true,
          children: [
            Gap(3.h),

            Center(
              child: Container(
                padding: EdgeInsets.all(4.w),
                decoration: BoxDecoration(
                    color: app.isDark() ? darkColor : AppUtil.serviceIconColour(ref)[currentTransaction.service.slug],
                    borderRadius: BorderRadius.circular(20.w)
                ),
                child: AppUtil.serviceIcons2(ref)[currentTransaction.service.slug],
              ),
            ),

            Gap(2.h),

            Center(
              child: Text(cFormatter.format(currentTransaction.amount), style: GoogleFonts.inter(
                  color: app.isDark() ? bgColour : darkColor, fontSize: 18.sp, fontWeight: FontWeight.bold
              )),
            ),

            Center(
              child: Text(currentTransaction.service.slug == 'banktransfer' ? '${currentTransaction.service.name}(NGN)' : '${currentTransaction.service.name}(${currentTransaction.provider})', style: GoogleFonts.manrope(
                  color: darkColor[2], fontWeight: FontWeight.w400, fontSize: 14.sp
              )),
            ),

            Gap(2.h),


            if ( ['banktransfer', 'fundinginbound'].contains(currentTransaction.service.slug))
              _transfer(currentTransaction),

            if ( currentTransaction.service.slug == 'airtime')
              _airtime(currentTransaction),

            if ( ['internetdata', 'cabletv', 'betting'].contains(currentTransaction.service.slug))
              _data(currentTransaction),

            if ( currentTransaction.service.slug == 'electricity')
              _power(currentTransaction),

            if ( currentTransaction.service.slug == 'cashoutwithdrawal')
              _cashout(currentTransaction),
          ],
        ),
      ),
    );

    return Scaffold(
      backgroundColor: app.isDark() ? darkColor : bgColour,
      body: SafeArea(
        child: Column(
          children: [

            AppNavBar(
                title: 'Receipt', 
                colour: app.isDark() ? darkColor[2] : darkColor,
                rightIcon: InkWell(
                  child: SvgPicture.asset(Asset.printer, color: app.isDark() ? darkColor[2] : darkColor),
                  onTap: () async {
                    await _printReceipt();
                  },
                ),
            ),

            Gap(1.h),

            Expanded(
              child: detailsWidget,
            ),

            // Show requery button for pending transactions
            if (currentTransaction.status.toUpperCase() == "PENDING")
              Container(
                width: 100.w,
                padding: EdgeInsets.symmetric(horizontal: 4.w),
                child: ElevatedButton(
                  onPressed: () => _requeryTransaction(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: tertiaryColour,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: 2.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(
                    'Re-query Transaction',
                    style: GoogleFonts.manrope(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),

            Gap(1.h),
          ],
        ),
      ),
    );
  }


  Widget _listItem(String title, String value, {bool border = true, bool isMoney = false}) {

    final app = ref.read(appProvider.notifier);

    FontWeight weight = FontWeight.w600;
    Color valueColour = app.isDark() ? darkColor[2] as Color : darkColor;

    if ( title.isNotEmpty && value.isEmpty ) {
      return const SizedBox.shrink();
    }

    if ( title == 'Status' ) {
      weight = FontWeight.w900;
      if ( value.toLowerCase() == 'successful' ) {
        valueColour = successColour;
      }

      if ( value.toLowerCase() == 'processing' || value.toLowerCase() == 'pending' ) {
        valueColour = warningColour[7] as Color;
      }

      if ( value.toLowerCase() == 'failed' ) {
        valueColour = errorColour;
      }
    }

    if ( title.isEmpty ) {
      valueColour = app.isDark() ? darkColor[2] as Color : darkColor[5] as Color;
    }

    TextStyle style = GoogleFonts.manrope(
        color: valueColour, fontSize: 15.sp, fontWeight: weight
    );

    if ( isMoney ) {
      style = GoogleFonts.inter(
          color: valueColour, fontSize: 15.sp, fontWeight: weight
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 15),
      decoration: BoxDecoration(
        border: border ? Border(
            bottom: BorderSide(
              width: 3.sp,
              color: app.isDark() ? darkColor[6] as Color : bgColour2
            )
        ) : const Border.fromBorderSide(BorderSide.none),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if ( title.isNotEmpty )
            Text(title, style: GoogleFonts.manrope(
                color: app.isDark() ? darkColor[4] : darkColor[5], fontSize: 14.sp
            )),

          Expanded(
            child: Text(value, textAlign: title.isNotEmpty ? TextAlign.right : TextAlign.left, style: style),
          ),
        ],
      ),
    );
  }
  
  Widget _appLogo() {

    return Container(
      margin: EdgeInsets.only(top: 3.h, bottom: 2.h),
      padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: bgColour,
        borderRadius: BorderRadius.circular(10)
      ),
      child: Center(
        child: Image.asset(Asset.logo, width: 12.h),
      ),
    );
  }


  Widget _transfer(TransactionModel payment) {
    return ListView(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        _listItem('Reference', payment.reference),
        _listItem('Status', payment.status),
        _listItem('Account Number', payment.recipient),
        _listItem('Name', payment.accountName),
        _listItem('Bank', payment.bankName),
        _listItem('Transfer Fee', cFormatter.format(payment.charge), isMoney: true),
        _listItem('Date', DateFormat('h:mm a - d/M/y').format(DateTime.parse(payment.createdAt))),
        _listItem('', payment.info, border: false, isMoney: true),
        _appLogo(),
      ],
    );
  }


  Widget _cashout(TransactionModel payment) {
    log(payment.toString());
    return ListView(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        _listItem('Status', payment.status),
        _listItem('RRN', payment.reference),
        _listItem('STAN', payment.stan),
        _listItem('PAN', payment.meta['pan'] ?? ''),
        _listItem('Holder', payment.accountName),
        _listItem('Charge', cFormatter.format(payment.charge), isMoney: true),
        _listItem('Date', DateFormat('h:mm a - d/M/y').format(DateTime.parse(payment.createdAt))),
        // _listItem('', payment.info, border: false, isMoney: true),
        _appLogo(),
      ],
    );
  }


  Widget _airtime(TransactionModel payment) {
    return ListView(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        _listItem('Status', payment.status),
        _listItem('Recipient', payment.recipient),
        _listItem('Reference', payment.reference),
        _listItem('Transaction Fee', cFormatter.format(payment.charge), isMoney: true),
        _listItem('Date/Time', parseDate(payment.createdAt)),
        _appLogo(),
      ],
    );
  }


  Widget _data(TransactionModel payment) {
    return ListView(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        _listItem('Status', payment.status),
        _listItem('Recipient', payment.recipient),
        _listItem('Reference', payment.reference),
        // _listItem('Package', payment.package),
        _listItem('Date', DateFormat('h:mm a - d/M/y').format(DateTime.parse(payment.createdAt))),
        _listItem('', payment.info, isMoney: true, border: false),
        _appLogo()
      ],
    );
  }

  Widget _power(TransactionModel payment) {
    return ListView(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        _listItem('Reference', payment.reference),
        _listItem('Status', payment.status),
        _listItem('Recipient', payment.recipient),
        _listItem('Token', payment.powerToken),
        _listItem('Name', payment.accountName),
        _listItem('Address', payment.address),
        _listItem('Service Fee', cFormatter.format(payment.charge), isMoney: true),
        _listItem('Total Amount', cFormatter.format(payment.amount + payment.charge), isMoney: true),
        _listItem('Date', DateFormat('h:mm a - d/M/y').format(DateTime.parse(payment.createdAt))),
        _listItem('', payment.info, isMoney: true, border: false),
        _appLogo(),
      ],
    );
  }
}
