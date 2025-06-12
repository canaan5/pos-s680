import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:kashpay_pos/app/contract/core/failures.dart';
import 'package:kashpay_pos/app/contract/i_payment_facade.dart';
import 'package:kashpay_pos/app/di/service_locator.dart';
import 'package:kashpay_pos/app/model/payment.dart';
import 'package:kashpay_pos/app/model/transaction.dart';
import 'package:kashpay_pos/app/prefs.dart';
import 'package:kashpay_pos/app/provider/app.dart';
import 'package:kashpay_pos/app/provider/loading.dart';
import 'package:kashpay_pos/app/provider/payment.dart';
import 'package:kashpay_pos/app/provider/user.dart';
import 'package:kashpay_pos/app/screen/transaction-detail.dart';
import 'package:kashpay_pos/app/utils/app-colors.dart';
import 'package:kashpay_pos/app/utils/app-dialog.dart';
import 'package:kashpay_pos/app/utils/app.dart';
import 'package:kashpay_pos/app/utils/printUtil.dart';
import 'package:kashpay_pos/app/widget/app-nav-bar.dart';
import 'package:kashpay_pos/app/widget/button.dart';
import 'package:kashpay_pos/app/widget/pin-input.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:simple_shadow/simple_shadow.dart';
import 'package:toastification/toastification.dart';

import '../../env.dart';


class ConfirmTransaction extends ConsumerStatefulWidget {
  const ConfirmTransaction({super.key});

  @override
  ConfirmTransactionState createState() => ConfirmTransactionState();
}

class ConfirmTransactionState extends ConsumerState<ConfirmTransaction> {
  
  final cFormatter = NumberFormat.simpleCurrency(name: 'NGN', decimalDigits: 2);

  Future<void> send(pin) async {

    final user = ref.watch(userProvider);
    final payment = ref.watch(paymentProvider);
    Map<String, dynamic> payload = {};
    var prefs = await SharedPreferences.getInstance();
    var tid = prefs.get('tid');

    String serviceSlug = payment.serviceId;

    ref.read(loadingProvider.notifier).show(context, 'Processing transaction, Please wait...');

    switch ( serviceSlug ) {
      case 'banktransfer':
        String narration = payment.narration;
        if ( narration.isEmpty ) {
          narration = user.name;
        }

        payload = {
          "account_number": payment.accountNumber,
          "bank_code": payment.bankCode,
          "bank": payment.bank,
          "amount": payment.amount,
          "account_name": payment.accountName,
          "narration": narration,
          "latitude": payment.latitude,
          "longitude": payment.longitude,
        };
        break;

      case 'internetdata':
        serviceSlug = 'internet-data';
        payload = {
          "amount": payment.package['amount'],
          "code": payment.package['code'],
          "network": payment.code == '' ? payment.provider.toLowerCase() : payment.code,
          "phone" : payment.recipient,
          "latitude": payment.latitude,
          "longitude": payment.longitude,
        };
        break;

      case 'airtime':
        payload = {
          "network": payment.provider.toLowerCase(),
          "amount": payment.amount,
          "phone" : payment.recipient,
          "latitude": payment.latitude,
          "longitude": payment.longitude,
        };
        break;
      case 'electricity':
        payload = {
          "amount": payment.amount,
          "type": payment.type.toLowerCase(),
          "code": payment.code,
          "name" : payment.name,
          "meter" : payment.recipient,
          "phone" : payment.phone,
          "address" : payment.address,
          "latitude": payment.latitude,
          "longitude": payment.longitude,
        };
        break;

      case 'cabletv':
        serviceSlug = 'cabletv';
        payload = {
          "provider": payment.provider.toLowerCase(),
          "account_id" : payment.recipient,
          "package": payment.package['code'],
          "phone" : payment.phone,
          "name" : payment.name,
          // "address" : payment.address,
          "latitude": payment.latitude,
          "longitude": payment.longitude,
        };
        break;

      case 'betting':
        payload = {
          "service": payment.service,
          "provider": payment.provider,
          "recipient" : payment.recipient,
          "amount": payment.amount,
          "name" : payment.name,
          "code" : payment.code,
          "latitude": payment.latitude,
          "longitude": payment.longitude,
        };
        break;
    }

    payload['save'] = payment.saveBeneficiary;
    payload['pin'] = pin;
    payload['CHANNEL'] =  ENV.channel;
    payload['DEVICE'] = ENV.device;
    payload['payment_data'] = payment.paymentData;

    Either<ServerFailure, Map<String, dynamic>> response;
    if ( serviceSlug == 'banktransfer' ) {
      response = await getIt<IPaymentFacade>().transfer(payload: payload);
    }
    else {
      response = await getIt<IPaymentFacade>().purchase(service: serviceSlug, payload: payload);
    }

    response.fold((failure) {
      ref.read(loadingProvider.notifier).hide(context);

      failure.map(
          serverError: (e) {
            AppDialog.showToast(context, ToastificationType.error, e.message);
          },
          apiFailure: (e) {
            if ( e.errors != null ) {
              AppDialog.showToast(context, ToastificationType.error, e.errors![e.errors!.keys.first].join('.\n'), seconds: 7);
            }
            else {
              AppDialog.showToast(context, ToastificationType.error, e.message);
            }
          }
      );
    }, (res) async {
      ref.read(loadingProvider.notifier).hide(context);

      context.pop();

      ref.read(userProvider.notifier).refreshDashboard();

      if ( res['success'] == true ) {
        AppDialog.showToast(context, ToastificationType.success, res['message']);

        if ( pin.toString().isNotEmpty ) {
          FlutterSecureStorage storage = const FlutterSecureStorage();
          storage.write(
            key: Prefs.pin,
            value: pin,
            iOptions: AppUtil.getIOSOptions(),
            aOptions: AppUtil.getAndroidOptions(),
          );
        }
      } else {
        AppDialog.showToast(context, ToastificationType.error, res['message'], seconds: 10);
      }

      TransactionModel transaction = TransactionModel.fromJson(res['data']);

      await UserProvider.methodChannel.invokeMethod('print-transaction', PrintUtil.transactionPrintData(user, transaction, tid.toString()));

      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (BuildContext context) {
            return TransactionDetail(transaction: transaction);
          },
        ),
      );

    });
  }

  @override
  Widget build(BuildContext context) {

    final app = ref.watch(appProvider.notifier);

    if ( app.isDark() ) {
      AppUtil.setBarColor(colorType: 'dark');
    }
    else {
      AppUtil.setBarColor(colorType: 'light');
    }

    final payment = ref.watch(paymentProvider);

    return Scaffold(
      backgroundColor: app.isDark() ? darkColor : bgColour,
      body: SafeArea(
        child: Column(
          children: [

            AppNavBar(title: 'Confirm Transaction', colour: app.isDark() ? bgColour : darkColor),

            Gap(2.h),

            Expanded(
              child: SimpleShadow(
                opacity: 0.02,
                color: app.isDark() ? darkColor[9] as Color : darkColor,
                offset: const Offset(1, 1),
                sigma: 5,
                child: Container(
                  width: 100.w,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  decoration: BoxDecoration(
                    color: app.isDark() ? darkColor[9] : Colors.white,
                    borderRadius: BorderRadius.circular(24)
                  ),
                  child: ListView(
                    shrinkWrap: true,
                    children: [

                      Gap(4.h),

                      Center(
                        child: Container(
                          padding: EdgeInsets.all(4.w),
                          decoration: BoxDecoration(
                              color: app.isDark() ? primaryColour  : primaryColour[5],
                              borderRadius: BorderRadius.circular(20.w)
                          ),
                          child: AppUtil.serviceIcons2(ref)[payment.serviceId],
                        ),
                      ),

                      Gap(2.h),

                      Center(
                        child: Text(cFormatter.format((payment.amount == 0 ? payment.package['amount'] : payment.amount)), style: GoogleFonts.inter(
                            color: app.isDark() ? darkColor[1] : darkColor, fontSize: 18.sp, fontWeight: FontWeight.bold
                        )),
                      ),

                      Center(
                        child: Text(payment.service.toLowerCase() == 'transfer' ? '${payment.service.toUpperCase()}(NGN)' : '${payment.service.toUpperCase()}(${payment.provider})', style: GoogleFonts.manrope(
                            color: app.isDark() ? darkColor[3] :  darkColor[5], fontWeight: FontWeight.w400, fontSize: 14.sp
                        )),
                      ),

                      Gap(2.h),

                      if ( ['banktransfer', 'fundinginbound'].contains(payment.serviceId.toLowerCase()))
                        _transfer(payment),

                      if ( payment.serviceId.toLowerCase() == 'airtime')
                        _airtime(payment),

                      if ( payment.serviceId.toLowerCase() == 'internetdata')
                        _data(payment),

                      if ( ['electricity', 'betting'].contains(payment.serviceId.toLowerCase()))
                        _power(payment),

                      if ( payment.serviceId.toLowerCase() == 'cabletv')
                        _tv(payment),

                      Gap(2.h),
                    ],
                  ),
                ),
              ),
            ),

            Gap(7.h),

            Align(
              alignment: Alignment.center,
              child: Button(
                onPressed: () => AppDialog.openBottomSheet(context, "Authorization", PinInput(onInput: (pin) => send(pin))),
                text: payment.service.toLowerCase() == 'transfer' ? "Send Now" : "Proceed",
              ),
            ),

            Gap(2.h)
          ],
        ),
      ),
    );
  }

  Widget _listItem(String title, String value, {bool border = true, bool isMoney = false}) {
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

    if ( title.isEmpty ) {
      valueColour = app.isDark() ? darkColor[2] as Color : darkColor[5] as Color;
    }

    TextStyle style = GoogleFonts.manrope(
        color: valueColour, fontSize: 15.sp, fontWeight: FontWeight.w600
    );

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


  Widget _transfer(PaymentModel payment) {
    return ListView(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [

        _listItem('Recipient', payment.accountName),

        _listItem('Account Number', payment.accountNumber),

        _listItem('Bank', payment.bank),

        _listItem('Transfer Fee', cFormatter.format(payment.fee), isMoney: true),

        _listItem('Total Amount', cFormatter.format((payment.amount == 0 ? payment.package['amount'] : payment.amount)+ payment.fee), isMoney: true),

        _listItem('Narration', payment.narration, border: false),

      ],
    );
  }

  Widget _data(PaymentModel payment) {
    return ListView(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [

        _listItem('Recipient', payment.recipient),
        _listItem('Network', payment.provider),
        _listItem('Transaction Fee', cFormatter.format(payment.fee), isMoney: true),
        _listItem('Package', payment.package['name']),
        _listItem('Total Amount', cFormatter.format(payment.package['amount'] + payment.fee), isMoney: true),
      ],
    );
  }

  Widget _power(PaymentModel payment) {
    return ListView(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [

        _listItem('Recipient', payment.recipient),
        _listItem('Name', payment.name),
        _listItem('Address', payment.address),
        _listItem('Provider', payment.package['title'] ?? payment.provider),
        _listItem('Service Fee', cFormatter.format(payment.fee), isMoney: true),
        _listItem('Total Amount', cFormatter.format(payment.amount + payment.fee), isMoney: true, border: false),
      ],
    );
  }

  Widget _tv(PaymentModel payment) {
    return ListView(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        _listItem('Recipient', payment.recipient),
        _listItem('Name', payment.name),
        _listItem('Address', payment.address),
        _listItem('Provider', payment.package['name']),
        _listItem('Service Fee', cFormatter.format(payment.fee), isMoney: true),
        _listItem('Total Amount', cFormatter.format((payment.amount == 0 ? payment.package['amount'] : payment.amount)+ payment.fee), isMoney: true, border: false),
      ],
    );
  }

  Widget _airtime(PaymentModel payment) {
    return ListView(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [

        _listItem('Recipient', payment.service.toLowerCase() == 'transfer' ? payment.accountName : payment.recipient, border: false),
        _listItem('Network', payment.provider),
        _listItem('Transaction Fee', cFormatter.format(payment.fees[0].amount), isMoney: true),
        _listItem('Total Amount', cFormatter.format(payment.amount + payment.fees[0].amount), isMoney: true),
      ],
    );
  }
}
