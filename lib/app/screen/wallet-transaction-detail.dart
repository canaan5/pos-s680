import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:kashpay_pos/app/model/wallet-transaction.dart';
import 'package:kashpay_pos/app/provider/app.dart';
import 'package:kashpay_pos/app/utils/app-colors.dart';
import 'package:kashpay_pos/app/utils/app.dart';
import 'package:kashpay_pos/app/widget/app-nav-bar.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:screenshot/screenshot.dart';
import 'package:simple_shadow/simple_shadow.dart';


class WalletTransactionDetail extends ConsumerStatefulWidget {
  const WalletTransactionDetail({super.key, required this.transaction});

  final WalletTransactionModel transaction;

  @override
  WalletTransactionDetailState createState() => WalletTransactionDetailState();
}

class WalletTransactionDetailState extends ConsumerState<WalletTransactionDetail> {
  
  final cFormatter = NumberFormat.simpleCurrency(name: 'NGN', decimalDigits: 2);
  final ScreenshotController _screenshotController = ScreenshotController();
  Widget detailsWidget = const SizedBox.shrink();

  @override
  void initState() {
    super.initState();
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
          color: app.isDark() ? darkColor : Colors.white,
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
                    color: app.isDark() ? darkColor : AppUtil.serviceIconColour(ref)[widget.transaction.service.toLowerCase()],
                    borderRadius: BorderRadius.circular(20.w)
                ),
                child: AppUtil.serviceIcons2(ref)[widget.transaction.service.toLowerCase()],
              ),
            ),

            Gap(2.h),

            Center(
              child: Text(cFormatter.format(widget.transaction.amount), style: GoogleFonts.inter(
                  color: app.isDark() ? bgColour : darkColor, fontSize: 18.sp, fontWeight: FontWeight.bold
              )),
            ),

            // if ( widget.transaction.service.toUpperCase() == 'TRANSFER')
              Center(
                child: Text(widget.transaction.service.toUpperCase(), style: GoogleFonts.manrope(
                    color: darkColor[5], fontWeight: FontWeight.w400, fontSize: 14.sp
                )),
              ),
            //
            // if ( widget.transaction.service.toUpperCase() != 'TRANSFER')
            //   Center(
            //     child: Text(widget.transaction.provider.isEmpty ? widget.transaction.service.toUpperCase() : widget.transaction.provider.toUpperCase(), style: GoogleFonts.manrope(
            //         color: darkColor[5], fontWeight: FontWeight.w400, fontSize: 14.sp
            //     )),
            //   ),

            Gap(2.h),


            ListView(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _listItem('Date', DateFormat('h:mm a - d/M/y').format(DateTime.parse(widget.transaction.createdAt))),
                _listItem('Type', widget.transaction.action),

                // if ( widget.transaction.service.toUpperCase() == 'TRANSFER')
                //   _listItem(widget.transaction.action == 'CREDIT' ? 'FROM' : "TO", widget.transaction.provider),

                _listItem('Reference', widget.transaction.reference),
                _listItem('Prev Balance', cFormatter.format(widget.transaction.prevBalance), isMoney: true),
                _listItem('New Balance', cFormatter.format(widget.transaction.newBalance), isMoney: true),
                _listItem('Status', widget.transaction.status),
                _listItem('', widget.transaction.info, isInfo: true, border: false),

              ],
            )
          ],
        ),
      ),
    );

    return Scaffold(
      backgroundColor: app.isDark() ? darkColor : bgColour,
      body: SafeArea(
        child: Column(
          children: [

            AppNavBar(title: 'Transaction Details', colour: app.isDark() ? Colors.white : darkColor),

            Gap(3.h),

            Expanded(
              child: detailsWidget,
            ),

            Gap(1.h)
          ],
        ),
      ),
    );
  }


  Widget _listItem(String title, String value, {bool border = true, bool isMoney = false, isInfo = false}) {

    final app = ref.read(appProvider.notifier);

    Color valueColour = app.isDark() ? darkColor[2] as Color : darkColor;

    if ( title.isNotEmpty && value.isEmpty ) {
      return const SizedBox.shrink();
    }

    if ( title == 'Status' ) {
      if ( value.toLowerCase() == 'successful' ) {
        valueColour = successColour;
      }

      if ( value.toLowerCase() == 'processing' ) {
        valueColour = warningColour;
      }

      if ( value.toLowerCase() == 'failed' ) {
        valueColour = errorColour;
      }
    }

    if ( title == 'Type' ) {
      if ( value.toLowerCase() == 'credit' ) {
        valueColour = successColour;
      }
      else {
        valueColour = errorColour;
      }
    }

    if ( title.isEmpty ) {
      valueColour = app.isDark() ? bgColour : darkColor[5] as Color;
    }

    TextStyle style = GoogleFonts.manrope(
        color: valueColour, fontSize: 15.sp, fontWeight: FontWeight.w600
    );

    if ( isInfo ) {
      style = GoogleFonts.inter(
          color: valueColour, fontSize: 15.sp, fontWeight: FontWeight.normal
      );
    }

    if ( isMoney ) {
      style = GoogleFonts.inter(
          color: valueColour, fontSize: 15.sp, fontWeight: FontWeight.w600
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
}
