import 'package:go_router/go_router.dart';
import 'package:kashpay_pos/app/screen/auth/activate.dart';
import 'package:kashpay_pos/app/screen/auth/enable-biometry.dart';
import 'package:kashpay_pos/app/screen/auth/set-password.dart';
import 'package:kashpay_pos/app/screen/auth/set-transaction-pin.dart';
import 'package:kashpay_pos/app/screen/auth/login.dart';
import 'package:kashpay_pos/app/screen/landing.dart';
import 'package:kashpay_pos/app/screen/loader.dart';
import 'package:kashpay_pos/app/screen/nav.dart';
import 'package:kashpay_pos/app/screen/print-manager.dart';
import 'package:kashpay_pos/app/screen/profile/transaction_pin/change-pin.dart';
import 'package:kashpay_pos/app/screen/profile/personal_details.dart';
import 'package:kashpay_pos/app/screen/profile/profile.dart';
import 'package:kashpay_pos/app/screen/profile/transaction_pin/pin_screen.dart';
import 'package:kashpay_pos/app/screen/service/all-services.dart';
import 'package:kashpay_pos/app/screen/service/cashout.dart';
import 'package:kashpay_pos/app/screen/transaction-detail.dart';
import 'package:kashpay_pos/app/screen/app_update.dart';
import 'package:kashpay_pos/app/utils/app.dart';
import 'package:kashpay_pos/app/model/transaction.dart';
import 'package:kashpay_pos/app/model/update_info.dart';
// VAS + transfer + transaction-history screens ported from the business app.
// They run on the device API (chopper PaymentApiService / device-token Dio) and
// gate every debit through the existing /transaction-pin/verify endpoint.
import 'package:kashpay_pos/app/biz/features/airtime/presentation/pages/airtime_page.dart';
import 'package:kashpay_pos/app/biz/features/data/presentation/pages/data_purchase_page.dart';
import 'package:kashpay_pos/app/biz/features/cable_tv/presentation/pages/cable_tv_page.dart';
import 'package:kashpay_pos/app/biz/features/electricity/presentation/pages/electricity_page.dart';
import 'package:kashpay_pos/app/biz/features/betting/presentation/pages/betting_page.dart';
import 'package:kashpay_pos/app/biz/features/transfer/presentation/screens/same_bank_transfer_screen.dart';
import 'package:kashpay_pos/app/biz/features/transfer/presentation/screens/send_money_screen.dart';
import 'package:kashpay_pos/app/biz/features/transfer/presentation/screens/send_to_username_screen.dart';
import 'package:kashpay_pos/app/biz/features/home/presentation/pages/transaction_history_page.dart';

final GoRouter router = GoRouter(routes: [
  GoRoute(path: "/", builder: (context, state) => const AppNavScreen()),
  GoRoute(path: '/loader', builder: (context, state) => const LoaderScreen()),
  GoRoute(path: '/landing', builder: (context, state) => const LandingScreen()),
  // Device activation / silent device-secret auth (binds the hardware).
  GoRoute(path: '/activate', builder: (context, state) => const ActivationScreen()),
  // Post-activation onboarding + login gate (operator credentials):
  // activation → set-password → set-pin → login → dashboard.
  GoRoute(path: '/set-password', builder: (context, state) => const SetPasswordScreen()),
  GoRoute(path: '/set-pin', builder: (context, state) => const SetTransactionPinScreen()),
  GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
  GoRoute(path: '/enable-biometry', builder: (context, state) => const EnableBiometryScreen()),

  // Full transaction history — ported business UI on the device /history feed
  // (this terminal's VAS + transfers + cashouts).
  GoRoute(path: '/history', builder: (context, state) => const TransactionHistoryPage()),

  // Mandatory OTA update gate. Reached when a build is force-updated (backend
  // mandatory flag or a 426 from the version floor). `extra` carries the
  // resolved UpdateInfo when available; otherwise the screen resolves it.
  GoRoute(
    path: '/app-update',
    builder: (context, state) =>
        AppUpdateScreen(info: state.extra as UpdateInfo?),
  ),

  // Transaction Pin (local app gating)
  GoRoute(path: '/pin', builder: (context, state) => const PinScreen()),
  GoRoute(path: '/pin/change-pin', builder: (context, state) => const ChangePinScreen()),

  // Profile
  GoRoute(path: '/profile', builder: (context, state) => const ProfileScreen()),
  GoRoute(path: '/print-manager', builder: (context, state) => const PrintManagerScreen()),
  GoRoute(path: '/profile/personal_details', builder: (context, state) => const PersonalDetailsScreen()),

  // Services — VAS/transfer screens are the ported business UI. Cashout keeps
  // the native EMV/print flow (no business-app equivalent).
  GoRoute(
    path: '/services',
    builder: (context, state) => AllServicesScreen(
      billsOnly: state.uri.queryParameters['bills'] == '1',
    ),
  ),
  GoRoute(path: '/airtime', builder: (context, state) => const AirtimePage()),
  GoRoute(path: '/data', builder: (context, state) => const DataPurchasePage()),
  GoRoute(path: '/cable-tv', builder: (context, state) => const CableTVPage()),
  GoRoute(path: '/electricity', builder: (context, state) => const ElectricityPage()),
  GoRoute(path: '/betting', builder: (context, state) => const BettingPage()),
  // Transfer is preceded by the Same Bank / Other Banks chooser on the home
  // tile. "Other Banks" passes ?exclude=090634 to hide Cashbridge from the bank
  // list; "Same Bank" routes to the Cashbridge username/account flow.
  GoRoute(
    path: '/transfer',
    builder: (context, state) => SendMoneyScreen(
      excludeBankCode: state.uri.queryParameters['exclude'],
    ),
  ),
  GoRoute(
    path: '/transfer/same-bank',
    builder: (context, state) => const SameBankTransferScreen(),
  ),
  GoRoute(
    path: '/transfer/username',
    builder: (context, state) => const SendToUsernameScreen(),
  ),
  GoRoute(path: '/cashout', builder: (context, state) => const Cashout()),

  GoRoute(
    path: '/receipt',
    builder: (context, state) {
      final transaction = state.extra as TransactionModel;
      // Auto-print for cashout transactions
      final autoPrint = transaction.service.slug == 'cashoutwithdrawal';
      return TransactionDetail(transaction: transaction, autoPrint: autoPrint);
    },
  ),
],

  navigatorKey: AppUtil.navigatorKey,

  initialLocation: "/loader",
);
