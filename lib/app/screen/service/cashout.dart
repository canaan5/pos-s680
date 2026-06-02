import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:kashpay_pos/app/model/transaction.dart';
import 'package:kashpay_pos/app/provider/app.dart';
import 'package:kashpay_pos/app/utils/app-colors.dart';
import 'package:kashpay_pos/app/utils/app.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:toastification/toastification.dart';

import '../../contract/i_user_facade.dart';
import '../../di/service_locator.dart';
import '../../provider/loading.dart';
import '../../provider/user.dart';
import '../../utils/app-dialog.dart';
import '../../widget/amount_input.dart';
import '../../widget/app-nav-bar.dart';
import '../../widget/button.dart';

class Cashout extends ConsumerStatefulWidget {
  const Cashout({super.key});

  @override
  CashoutState createState() => CashoutState();
}

class CashoutState extends ConsumerState<Cashout> {
  final cFormatter = NumberFormat.simpleCurrency(name: 'NGN', decimalDigits: 2);

  bool cardDetected = false;
  String amount = '0.00';
  String accountType = '00';
  bool isTransactionInProgress = false;
  bool isEventHandlerActive = false;
  bool isProcessingCardDetection = false;
  Timer? _transactionTimeout;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    // Clean up event channel handler when widget is disposed
    _cleanupEventHandler();
    _transactionTimeout?.cancel();
    super.dispose();
  }

  // Clean up event channel handler
  void _cleanupEventHandler() {
    if (isEventHandlerActive) {
      UserProvider.eventChannel.setMessageHandler(null);
      isEventHandlerActive = false;
    }
  }

  // Reset form to initial state
  void _resetForm() {
    setState(() {
      cardDetected = false;
      amount = '0.00';
      accountType = '00';
      isTransactionInProgress = false;
      isProcessingCardDetection = false;
    });
    _transactionTimeout?.cancel();
    _cleanupEventHandler();
  }


  // Validate inputs before proceeding
  bool _validateInputs() {
    if (amount == '0.00' || double.parse(amount) <= 0) {
      AppDialog.showToast(context, ToastificationType.error, 'Please enter a valid amount');
      return false;
    }

    if (accountType.isEmpty) {
      AppDialog.showToast(context, ToastificationType.error, 'Please select an account type');
      return false;
    }

    return true;
  }

  // Step 1: Validate and initiate payment flow
  Future<void> initiatePayment() async {
    if (!_validateInputs()) return;

    // Prevent multiple simultaneous transactions
    if (isTransactionInProgress) {
      AppDialog.showToast(context, ToastificationType.warning, 'Transaction already in progress');
      return;
    }

    setState(() {
      isTransactionInProgress = true;
    });

    // Proceed to card request
    await requestCard();
  }

  // Step 2: Request card insertion
  Future<void> requestCard() async {
    showDialog(
      barrierDismissible: false,
      barrierColor: bgColour,
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: bgColour,
        content: SizedBox(
          height: 98.h ,
          width: 100.w,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[

              Expanded(child: Image.asset("assets/images/insert_card.webp")),

              const Text("Please Insert Card", style: TextStyle(fontWeight: FontWeight.w500, fontSize: 18, color: darkColor)),

              Gap(3.h),

              Button(
                onPressed: () async {
                  // Cancel the operation
                  try {
                    await UserProvider.methodChannel.invokeMethod('cancel-transaction');
                  } catch (e) {
                    print('Error cancelling transaction: $e');
                  }
                  _resetForm();
                  context.pop();
                },
                text: 'CANCEL',
                colour: Colors.red,
                block: true,
              ),
            ],
          ),
        ),
      ),
    );

    // Clean up any existing handler before setting a new one
    _cleanupEventHandler();

    // Set up event handler for card detection with proper state tracking
    isEventHandlerActive = true;
    UserProvider.eventChannel.setMessageHandler(_cashoutMessages);

    try {
      // Set up transaction timeout (2 minutes)
      _transactionTimeout = Timer(const Duration(minutes: 2), () {
        print('Transaction timeout reached');
        _cleanupEventHandler();
        _resetForm();
        if (Navigator.canPop(context)) {
          context.pop();
        }
        AppDialog.showToast(context, ToastificationType.error, 'Transaction timeout. Please try again.');
      });

      // Request card insertion
      await UserProvider.methodChannel.invokeMethod('request-card');
    } catch (e) {
      print('Error requesting card: $e');
      _transactionTimeout?.cancel();
      _cleanupEventHandler();
      _resetForm();
      if (Navigator.canPop(context)) {
        context.pop();
      }
      AppDialog.showToast(context, ToastificationType.error, 'Failed to request card: $e');
    }
  }

  // Step 3: Process cashout when card is detected
  Future<void> processCashout() async {
    ref.read(loadingProvider.notifier).show(context, "Processing transaction...");

    await UserProvider.methodChannel.invokeMethod('cashout', <String, String> {
      'amount': amount,
      'accountType': accountType
    });
  }

  Future<Object?> _cashoutMessages(Object? message) async {

    print('EventChannel: $message');

    // Check if event handler is still active
    if (!isEventHandlerActive) {
      print('Event handler not active, ignoring message');
      return null;
    }

    // The JSON codec can hand back a Map<dynamic, dynamic>; a hard cast to
    // Map<String, dynamic> throws. Normalise defensively instead.
    if (message is! Map) {
      print('Ignoring non-map event: $message');
      return null;
    }
    final response = Map<String, dynamic>.from(message);
    if ( response['success'] == true ) {
      // action event
      if ( response['type'] == 'ACTION' ) {
        switch(response['action']) {
          case 'CARD_DETECTED':

            // Prevent duplicate processing with enhanced checks
            if (cardDetected || isProcessingCardDetection) {
              print('Card already detected or processing in progress, ignoring duplicate event');
              return null;
            }

            // Set processing flag immediately to prevent race conditions
            isProcessingCardDetection = true;

            setState(() {
              cardDetected = true;
            });

            try {
              // Close the insert card dialog
              if (Navigator.canPop(context)) {
                context.pop();
              }

              // Process the cashout transaction
              await processCashout();
            } catch (e) {
              print('Error processing cashout: $e');
              AppDialog.showToast(context, ToastificationType.error, 'Transaction failed: $e');
              _resetForm();
            } finally {
              // Reset processing flag
              isProcessingCardDetection = false;
            }

            break;

          case 'INFO':
            ref.read(loadingProvider.notifier).show(context, response['content']);
            break;

          case 'CANCEL':
          case 'CANCELLED':
          case 'TIMEOUT':
          case 'MULTI_CARD':
          case 'GENERAL_ERROR':
          case 'CARD_BLOCKED':
          case 'EMV_ERROR':
          case 'CASHOUT_ERROR':
            ref.read(loadingProvider.notifier).hide(context);
            // Close insert card dialog if open
            if (Navigator.canPop(context)) {
              context.pop();
            }
            AppDialog.showToast(context, ToastificationType.error, response['content'], seconds: 8);
            _resetForm();
            break;

          case 'MESSAGE_READY':
            final content = jsonDecode(response['content']) as Map<String, dynamic>;
            final iccData = '${content['iccData'] ?? ''}';

            // Normalize the native EMV payload (built in MainActivity.kt) into
            // the cashbridgepay POST /v1/business/pos/cashouts contract. The
            // terminal + business are resolved server-side from the device
            // token; `amount` is already in minor units (kobo) natively.
            final cashoutPayload = <String, dynamic>{
              'idempotency_key': '${content['serial'] ?? ref.read(userProvider).serial}-${DateTime.now().millisecondsSinceEpoch}',
              'amount_minor': int.tryParse('${content['amount']}') ?? double.tryParse('${content['amount']}')?.round() ?? 0,
              'fee_minor': int.tryParse('${content['fee'] ?? content['surcharge'] ?? 0}') ?? 0,
              'pan': content['pan'],
              'track2': content['track2'],
              'pin_block': content['pinBlock'],
              'expiry': content['expireDate'],
              'icc_data': iccData,
            };
            if (content['processor'] != null) {
              cashoutPayload['processor'] = content['processor'];
            }

            await getIt<IUserFacade>().cashOut(payload: cashoutPayload).then((response) {response
                .fold(
                    (failure) {

                      UserProvider.methodChannel.invokeMethod('end-transaction', <String, String> {
                        'field39': "88",
                        'field55': iccData
                      });

                      ref.read(loadingProvider.notifier).hide(context);

                      failure.map(
                          serverError: (e) {
                            AppDialog.showToast(context, ToastificationType.error, e.message);
                          },
                          apiFailure: (e) {
                            AppDialog.showToast(context, ToastificationType.error, e.message);
                          }
                      );

                      _resetForm();
                },
                    (res) async {

                      ref.read(loadingProvider.notifier).hide(context);

                      // /pos/cashouts envelope: { success, message,
                      // data:{cashout_id, state, stan, rrn, auth_code, response_code} }.
                      final data = (res['data'] ?? const {}) as Map<String, dynamic>;
                      final responseCode = '${data['response_code'] ?? '00'}';

                      AppDialog.showToast(context, ToastificationType.success, '${res['message'] ?? 'Cashout processed'}', seconds: 8);

                      UserProvider.methodChannel.invokeMethod('end-transaction', <String, String> {
                        'field39': responseCode,
                        'field55': iccData
                      });

                      await Future.delayed(const Duration(milliseconds: 500));

                      // Build the receipt transaction from the device-API shape.
                      final transaction = TransactionModel.fromJson({
                        'service': {'id': 6, 'slug': 'cashoutwithdrawal', 'name': 'CASHOUT/WITHDRAWAL'},
                        'amount': (int.tryParse('${content['amount']}') ?? double.tryParse('${content['amount']}')?.round() ?? 0) / 100,
                        'reference': '${data['rrn'] ?? data['cashout_id'] ?? ''}',
                        'stan': '${data['stan'] ?? ''}',
                        'status': '${data['state'] ?? ''}',
                        'response_code': responseCode,
                        'response_msg': '${res['message'] ?? ''}',
                        'meta': {'auth_code': data['auth_code'], 'cashout_id': data['cashout_id']},
                      });

                      ref.read(userProvider.notifier).refreshDashboard();
                      _resetForm();

                      // Navigate to receipt screen with auto-print enabled
                      context.go('/receipt', extra: transaction);
                    }
            );
            });

            break;
        }
      }

      // message event
    }
    else {

    }

    print(response);
  }


  @override
  Widget build(BuildContext context) {

    final app = ref.watch(appProvider);

    if ( app.theme == ThemeMode.light ) {
      AppUtil.setBarColor(colorType: 'white');
    }
    else {
      AppUtil.setBarColor(colorType: 'dark');
    }

    return Scaffold(
      backgroundColor: app.theme == ThemeMode.light ? Colors.white : darkColor,
      body: SafeArea(
        child: SizedBox(
          height: 97.h,
          width: 100.w,
          child: StreamBuilder<Object>(
              stream: null,
              builder: (context, snapshot) {
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  child: Column(
                    children: [
                      // Header

                      const AppNavBar(title: 'Cashout/Withdrawal'),

                      Gap(5.h),

                      AmountInput(onInput: (inputAmount) => setState(() => amount = inputAmount)),

                      Gap(5.h),

                      Expanded(
                        child: Column(
                          children: [

                            SizedBox(height: 1.h),


                            // Account Types
                            Row(
                              children: [
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () => setState(() => accountType = '00'),
                                    child: Container(
                                      padding: const EdgeInsets.all(20),
                                      decoration: BoxDecoration(
                                          border: Border.all(color: (app.theme == ThemeMode.light ? darkColor[2] : darkColor[8]) as Color, width: 1),
                                          color: accountType == '00' ? app.theme == ThemeMode.light ? darkColor : primaryColour : app.theme == ThemeMode.light ? darkColor[1] : darkColor
                                      ),
                                      child: Text('DEFAULT', textAlign: TextAlign.center, style: GoogleFonts.manrope(color: accountType == '00' ? app.theme == ThemeMode.light ? Colors.white : darkColor[2] : app.theme == ThemeMode.light ? darkColor[4] : darkColor[6], fontSize: 16, fontWeight: accountType == '00' ? FontWeight.w900 : FontWeight.bold)),
                                    ),
                                  ),
                                ),

                                const SizedBox(width: 5),

                                Expanded(
                                  child: GestureDetector(
                                    onTap: () => setState(() => accountType = '10'),
                                    child: Container(
                                      padding: const EdgeInsets.all(20),
                                      decoration: BoxDecoration(
                                          border: Border.all(color: (app.theme == ThemeMode.light ? darkColor[2] : darkColor[8]) as Color, width: 1),
                                          color: accountType == '10' ? app.theme == ThemeMode.light ? darkColor : primaryColour : app.theme == ThemeMode.light ? darkColor[1] : darkColor
                                      ),
                                      child: Text('SAVINGS', textAlign: TextAlign.center, style: GoogleFonts.manrope(color: accountType == '10' ? app.theme == ThemeMode.light ? Colors.white : darkColor[2] : app.theme == ThemeMode.light ? darkColor[4] : darkColor[6], fontSize: 16, fontWeight: accountType == '10' ? FontWeight.w900 : FontWeight.bold)),
                                    ),
                                  ),
                                )
                              ],
                            ),

                            const SizedBox(height: 5),

                            Row(
                              children: [
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () => setState(() => accountType = '20'),
                                    child: Container(
                                      padding: const EdgeInsets.all(20),
                                      decoration: BoxDecoration(
                                          border: Border.all(color: (app.theme == ThemeMode.light ? darkColor[2] : darkColor[8]) as Color, width: 1),
                                          color: accountType == '20' ? app.theme == ThemeMode.light ? darkColor : primaryColour : app.theme == ThemeMode.light ? darkColor[1] : darkColor
                                      ),
                                      child: Text('CURRENT', textAlign: TextAlign.center, style: GoogleFonts.manrope(color: accountType == '20' ? app.theme == ThemeMode.light ? Colors.white : darkColor[2] : app.theme == ThemeMode.light ? darkColor[4] : darkColor[6], fontSize: 16, fontWeight: accountType == '20' ? FontWeight.w900 : FontWeight.bold)),
                                    ),
                                  ),
                                ),

                                const SizedBox(width: 5),

                                Expanded(
                                  child: GestureDetector(
                                    onTap: () => setState(() => accountType = '30'),
                                    child: Container(
                                      padding: const EdgeInsets.all(20),
                                      decoration: BoxDecoration(
                                          border: Border.all(color: (app.theme == ThemeMode.light ? darkColor[2] : darkColor[8]) as Color, width: 1),
                                          color: accountType == '30' ? app.theme == ThemeMode.light ? darkColor : primaryColour : app.theme == ThemeMode.light ? darkColor[1] : darkColor
                                      ),
                                      child: Text('CREDIT', textAlign: TextAlign.center, style: GoogleFonts.manrope(color: accountType == '30' ? app.theme == ThemeMode.light ? Colors.white : darkColor[2] : app.theme == ThemeMode.light ? darkColor[4] : darkColor[6], fontSize: 16, fontWeight: accountType == '30' ? FontWeight.w900 : FontWeight.bold)),
                                    ),
                                  ),
                                )
                              ],
                            ),

                            const Spacer(),

                            Button(
                              onPressed: () => initiatePayment(),
                              text: isTransactionInProgress ? 'PROCESSING...' : 'PAY',
                              block: true,
                              disabled: amount == '0.00' || double.parse(amount) <= 0 || isTransactionInProgress,
                            ),

                            Gap(5.h)
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }
          ),
        ),
      ),
    );
  }
}
