import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:kashpay_pos/app/contract/core/failures.dart';
import 'package:kashpay_pos/app/contract/i_payment_facade.dart';
import 'package:kashpay_pos/app/contract/i_user_facade.dart';
import 'package:kashpay_pos/app/di/service_locator.dart';
import 'package:kashpay_pos/app/model/payment.dart';
import 'package:kashpay_pos/app/model/service.dart';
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
    var prefs = await SharedPreferences.getInstance();
    var tid = prefs.get('tid');

    final String serviceSlug = payment.serviceId;

    ref.read(loadingProvider.notifier).show(context, 'Processing transaction, Please wait...');

    // Verify the operator's transaction PIN server-side before any debit. The
    // device API takes no `pin` in the purchase/transfer body (unlike the
    // legacy backend); /transaction-pin/verify is the gate.
    final pinOk = (await getIt<IUserFacade>().verifyPin(payload: {'pin': pin}))
        .fold((_) => false, (_) => true);
    if (!pinOk) {
      ref.read(loadingProvider.notifier).hide(context);
      AppDialog.showToast(context, ToastificationType.error, 'Incorrect transaction PIN');
      return;
    }

    // Amount in major units (naira). Data/cable amounts come from the chosen
    // plan (payment.amount is left 0 for those by onPackage).
    final double amount = (serviceSlug == 'internetdata' || serviceSlug == 'cabletv')
        ? ((payment.package['amount'] as num?)?.toDouble() ?? payment.amount)
        : payment.amount;

    // The network/provider slug the backend expects (lowercase). The select
    // widgets stash the slug in payment.code (id); fall back to the display name.
    final String slug = (payment.code.isNotEmpty ? payment.code : payment.provider).toLowerCase();

    Either<ServerFailure, Map<String, dynamic>> response;

    if (serviceSlug == 'banktransfer') {
      String narration = payment.narration;
      if (narration.isEmpty) narration = user.name;
      response = await getIt<IPaymentFacade>().transfer(payload: {
        'account_number': payment.accountNumber,
        'bank_code': payment.bankCode,
        'amount': amount.toStringAsFixed(2), // transfer amount is a decimal string
        'narration': narration,
        'save_beneficiary': payment.saveBeneficiary,
      });
    } else {
      late String purchaseService;
      late Map<String, dynamic> payload;
      switch (serviceSlug) {
        case 'airtime':
          purchaseService = 'airtime';
          payload = {'network': slug, 'phone': payment.recipient, 'amount': amount};
          break;
        case 'internetdata':
          purchaseService = 'data';
          payload = {
            'network': slug,
            'phone': payment.recipient,
            'plan_code': (payment.package['code'] ?? '').toString(),
            'amount': amount,
          };
          break;
        case 'electricity':
          purchaseService = 'electricity';
          payload = {
            'disco': payment.code,
            'meter_number': payment.recipient,
            'meter_type': payment.type.toLowerCase(),
            'amount': amount,
          };
          break;
        case 'cabletv':
          purchaseService = 'cable';
          payload = {
            'provider': slug,
            'smartCardNumber': payment.recipient,
            'bouquet_code': (payment.package['code'] ?? '').toString(),
            'amount': amount,
          };
          break;
        case 'betting':
          purchaseService = 'betting';
          payload = {'provider': payment.provider, 'customer_id': payment.recipient, 'amount': amount};
          break;
        default:
          ref.read(loadingProvider.notifier).hide(context);
          AppDialog.showToast(context, ToastificationType.error, 'Unsupported service');
          return;
      }
      response = await getIt<IPaymentFacade>().purchase(service: purchaseService, payload: payload);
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
        AppDialog.showToast(context, ToastificationType.success, (res['message'] ?? 'Transaction successful').toString());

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
        AppDialog.showToast(context, ToastificationType.error, (res['message'] ?? 'Transaction failed').toString(), seconds: 10);
      }

      final TransactionModel transaction = _buildTransaction(payment, amount, (res['data'] as Map<String, dynamic>?) ?? const {});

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

  // Maps a device VAS response (BillPaymentResponse / TransferResponse) into the
  // firmware's TransactionModel for the receipt + print path. The device
  // responses carry no ServiceModel (which TransactionModel requires), so it's
  // built from the in-flight payment context.
  TransactionModel _buildTransaction(PaymentModel payment, double amount, Map<String, dynamic> data) {
    final bool isTransfer = payment.serviceId == 'banktransfer';
    final double fee = (num.tryParse('${data['fee']}') ?? payment.fee).toDouble();
    return TransactionModel(
      service: ServiceModel(slug: payment.serviceId, name: payment.service),
      provider: payment.provider,
      amount: (num.tryParse('${data['amount']}') ?? amount).toDouble(),
      charge: fee,
      totalAmount: amount + fee,
      reference: (data['reference'] ?? data['id'] ?? '').toString(),
      status: (data['status'] ?? 'successful').toString(),
      recipient: isTransfer ? payment.accountNumber : payment.recipient,
      bankName: isTransfer ? (data['bank_name'] ?? payment.bank).toString() : payment.provider,
      accountName: isTransfer ? (data['account_name'] ?? payment.accountName).toString() : payment.name,
      address: payment.address,
      powerToken: (data['token'] ?? '').toString(),
      createdAt: (data['completed_at'] ?? data['created_at'] ?? '').toString(),
      meta: data,
    );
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
