import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
  // Bumped on reset to remount the inline keypad so its internal amount clears.
  int amountResetToken = 0;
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
      amountResetToken++;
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
    final amountLabel = '₦${NumberFormat('#,##0.00').format(double.tryParse(amount) ?? 0)}';

    showDialog(
      barrierDismissible: false,
      barrierColor: Colors.black54,
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.white,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[

              Text('CASHOUT', style: GoogleFonts.inter(fontSize: 12, letterSpacing: 1, color: darkColor[4], fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              Text(amountLabel, style: const TextStyle(fontFamily: 'ClashDisplay', fontSize: 28, fontWeight: FontWeight.w700, letterSpacing: -0.48, color: Color(0xFF010101))),

              const SizedBox(height: 16),
              Image.asset("assets/images/insert_card.webp", height: 180, fit: BoxFit.contain),
              const SizedBox(height: 16),

              const Text("Insert or tap card", style: TextStyle(fontFamily: 'ClashDisplay', fontWeight: FontWeight.w600, fontSize: 18, letterSpacing: -0.48, color: Color(0xFF010101))),
              const SizedBox(height: 6),
              Text(
                "Insert, swipe or tap the customer's card on the terminal to continue.",
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(fontSize: 13, height: 1.4, color: darkColor[5]),
              ),

              const SizedBox(height: 24),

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
                text: 'Cancel',
                outline: true,
                block: false,
                size: double.infinity,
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

    // Never print the raw native event: the MESSAGE_READY payload carries cleartext PAN,
    // track2 and the PIN block (PCI-DSS). Log only the non-sensitive event envelope.
    if (message is Map) {
      debugPrint('EventChannel event: type=${message['type']} action=${message['action']} success=${message['success']}');
    }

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
            // Idempotency key must be STABLE for one physical card transaction so a retried
            // HTTP attempt (interceptor re-auth, network blip on the response leg) replays the
            // SAME backend cashout instead of creating a second one (double cardholder debit).
            // Derive it from the device serial + the EMV trace/STAN of this transaction, which
            // are fixed once the kernel has read the card — NOT wall-clock time (which changed
            // per attempt and defeated the backend's idempotency dedup entirely).
            final serial = '${content['serial'] ?? ref.read(userProvider).serial}';
            final emvTrace = '${content['stan'] ?? content['traceNo'] ?? content['atc'] ?? content['cardSequenceNumber'] ?? ''}';
            final idemKey = emvTrace.isNotEmpty
                ? '$serial-$emvTrace-${content['amount']}'
                : '$serial-${content['amount']}-${content['pan']}';
            final cashoutPayload = <String, dynamic>{
              'idempotency_key': idemKey,
              'amount_minor': int.tryParse('${content['amount']}') ?? double.tryParse('${content['amount']}')?.round() ?? 0,
              'fee_minor': int.tryParse('${content['fee'] ?? content['surcharge'] ?? 0}') ?? 0,
              'pan': content['pan'],
              'track2': content['track2'],
              'pin_block': content['pinBlock'],
              'expiry': content['expireDate'],
              'icc_data': iccData,
              // Device audit set: EMV tags the kernel already decoded + device telemetry.
              // The backend stores these for receipts/disputes; it does NOT trust them for
              // money movement (it re-derives card type/masked PAN and builds ISO from icc_data).
              'cardholder_name': content['cardHolderName'],
              'aid': content['aid'],
              'tvr': content['tvr'],
              'tsi': content['tsi'],
              'card_sequence': content['cardSequenceNumber'],
              'service_code': content['serviceCode'],
              'device': content['device'],
              'version': content['version'],
              'channel': content['channel'],
              // Terminal geolocation (best-effort; null when no GPS fix / permission denied).
              'latitude': content['latitude'],
              'longitude': content['longitude'],
              'location_accuracy': content['locationAccuracy'],
            };
            if (content['processor'] != null) {
              cashoutPayload['processor'] = content['processor'];
            }

            // PIN is captured and we're about to go online — start the
            // processing countdown so the agent can gauge how long the switch
            // is taking. hide() (success/failure/cancel) cancels it.
            ref.read(loadingProvider.notifier).show(context, "Processing transaction...");
            ref.read(loadingProvider.notifier).startCountdown();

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

                      // /pos/cashouts envelope: { success, message, data:{ cashout_id,
                      // state, approved, response_code, response_message, stan, rrn,
                      // auth_code, amount_minor, fee_minor, total_minor, currency,
                      // pan_masked, card_type, cardholder_name, business_date, created_at } }.
                      final data = (res['data'] ?? const {}) as Map<String, dynamic>;

                      // The backend always echoes the issuer's DE39 response code. Never
                      // assume approval — defaulting to '00' would tell the EMV kernel the
                      // txn was approved even on a decline. Fall back to '05' (do not
                      // honour) so a missing/empty code declines the card, never approves it.
                      final rawCode = '${data['response_code'] ?? ''}';
                      final responseCode = rawCode.isNotEmpty ? rawCode : '05';
                      final approved = data['approved'] == true || rawCode == '00';
                      final responseMessage =
                          '${data['response_message'] ?? res['message'] ?? ''}';

                      // Amounts come back as integer minor units (kobo) → major for display.
                      double major(dynamic minor) => (num.tryParse('$minor') ?? 0) / 100;
                      final amountMajor = data['amount_minor'] != null
                          ? major(data['amount_minor'])
                          : (int.tryParse('${content['amount']}') ?? double.tryParse('${content['amount']}')?.round() ?? 0) / 100;
                      final feeMajor = major(data['fee_minor']);
                      final totalMajor = data['total_minor'] != null
                          ? major(data['total_minor'])
                          : amountMajor + feeMajor;

                      AppDialog.showToast(
                        context,
                        approved ? ToastificationType.success : ToastificationType.error,
                        responseMessage.isNotEmpty ? responseMessage : '${res['message'] ?? 'Cashout processed'}',
                        seconds: 8,
                      );

                      UserProvider.methodChannel.invokeMethod('end-transaction', <String, String> {
                        'field39': responseCode,
                        'field55': iccData
                      });

                      await Future.delayed(const Duration(milliseconds: 500));

                      // Build the receipt transaction from the device-API shape.
                      final transaction = TransactionModel.fromJson({
                        'service': {'id': 6, 'slug': 'cashoutwithdrawal', 'name': 'CASHOUT/WITHDRAWAL'},
                        'amount': amountMajor,
                        'charge': feeMajor,
                        'total_amount': totalMajor,
                        'reference': '${data['rrn'] ?? data['cashout_id'] ?? ''}',
                        'stan': '${data['stan'] ?? ''}',
                        // Agent-facing receipt outcome. The backend `state` is its internal
                        // money-safety label — an ambiguous code like F39=96 is `timeout`
                        // (kept for requery/reversal), but to the agent that simply means NOT
                        // approved → do not dispense cash. Show SUCCESSFUL/DECLINED off the
                        // `approved` flag, never the raw `timeout`/`paid_out` state. The exact
                        // outcome stays visible via response_code (96) + response_msg below.
                        'status': approved ? 'SUCCESSFUL' : 'DECLINED',
                        'account_name': '${data['cardholder_name'] ?? ''}',
                        'response_code': rawCode,
                        'response_msg': responseMessage,
                        'created_at': '${data['created_at'] ?? ''}',
                        // Receipt/print meta. cashoutPrintData reads the camelCase keys
                        // (holderName/cardType/authCode/aid/expireDate/tid/pan); the
                        // _cashout detail widget reads meta['pan']. Backend `data` is
                        // authoritative for masked PAN / card type / holder; EMV `content`
                        // supplies the tags the switch doesn't echo (aid, expiry, tid).
                        'meta': {
                          'cashout_id': data['cashout_id'],
                          'pan': data['pan_masked'] ?? content['pan'],
                          'holderName': data['cardholder_name'] ?? content['cardHolderName'],
                          'cardType': data['card_type'] ?? content['cardType'],
                          'authCode': data['auth_code'],
                          'auth_code': data['auth_code'],
                          'aid': content['aid'],
                          'expireDate': content['expireDate'],
                          'tid': content['tid'],
                          'mid': content['mid'],
                          'card_type': data['card_type'],
                          'business_date': data['business_date'],
                          'currency': data['currency'],
                        },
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
      // Native error events (sendActionError) arrive with success:false. This branch was
      // previously empty, so any card-read/EMV/timeout error left the loading + insert-card
      // dialogs up and isTransactionInProgress stuck — the terminal froze until the 2-minute
      // watchdog fired. Tear the UI down and surface the error so the agent can retry.
      ref.read(loadingProvider.notifier).hide(context);
      if (Navigator.canPop(context)) {
        context.pop();
      }
      final errMsg = '${response['content'] ?? response['message'] ?? 'Transaction failed. Please try again.'}';
      AppDialog.showToast(context, ToastificationType.error, errMsg, seconds: 8);
      _resetForm();
    }
  }


  // ─── UI helpers (Cashbridge Business styling) ───
  Widget _sectionLabel(String text, dynamic app) {
    return Text(
      text,
      style: TextStyle(
        fontFamily: 'ClashDisplay',
        fontSize: 14,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.2,
        color: app.theme == ThemeMode.light ? const Color(0xFF010101) : darkColor[2],
      ),
    );
  }

  Widget _accountChip(String label, String value, dynamic app) {
    final selected = accountType == value;
    final light = app.theme == ThemeMode.light;
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => setState(() => accountType = value),
        child: Container(
          height: 52,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected
                ? primaryColour
                : (light ? const Color(0xFFF1F1F1) : darkColor[9]),
            borderRadius: BorderRadius.circular(12),
            border: selected
                ? null
                : Border.all(
                    color: (light ? const Color(0xFFE6E6E6) : darkColor[8]) as Color,
                    width: 1,
                  ),
          ),
          child: Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: selected
                  ? Colors.white
                  : (light ? const Color(0xFF555555) : darkColor[4]),
            ),
          ),
        ),
      ),
    );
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
                final amountValue = double.tryParse(amount) ?? 0;
                final hasAmount = amountValue > 0;
                final amountLabel = '₦${NumberFormat('#,##0.00').format(amountValue)}';

                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const AppNavBar(title: 'Cashout/Withdrawal'),

                      SizedBox(height: 1.h),

                      // Live amount display, driven by the inline keypad below.
                      Center(
                        child: Column(
                          children: [
                            Text(
                              'ENTER AMOUNT',
                              style: GoogleFonts.inter(
                                fontSize: 11,
                                letterSpacing: 1,
                                fontWeight: FontWeight.w600,
                                color: darkColor[4],
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              amountLabel,
                              style: TextStyle(
                                fontFamily: 'ClashDisplay',
                                fontSize: 40,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.48,
                                color: hasAmount
                                    ? (app.theme == ThemeMode.light ? const Color(0xFF010101) : darkColor[2])
                                    : darkColor[4],
                              ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 2.h),

                      _sectionLabel('Account type', app),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          _accountChip('Default', '00', app),
                          const SizedBox(width: 10),
                          _accountChip('Savings', '10', app),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          _accountChip('Current', '20', app),
                          const SizedBox(width: 10),
                          _accountChip('Credit', '30', app),
                        ],
                      ),

                      SizedBox(height: 1.h),

                      // Always-visible keypad fills the remaining space.
                      Expanded(
                        child: AmountInput(
                          key: ValueKey(amountResetToken),
                          onInput: (inputAmount) => setState(() => amount = inputAmount),
                        ),
                      ),

                      Padding(
                        padding: EdgeInsets.only(top: 1.h, bottom: 2.h),
                        child: Button(
                          onPressed: () => initiatePayment(),
                          text: isTransactionInProgress
                              ? 'Processing…'
                              : (hasAmount ? 'Pay $amountLabel' : 'Pay'),
                          block: true,
                          disabled: !hasAmount || isTransactionInProgress,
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
