import 'package:go_router/go_router.dart';
import 'package:kashpay_pos/app/screen/auth/activate.dart';
import 'package:kashpay_pos/app/screen/auth/enable-biometry.dart';
import 'package:kashpay_pos/app/screen/auth/set-password.dart';
import 'package:kashpay_pos/app/screen/auth/set-transaction-pin.dart';
import 'package:kashpay_pos/app/screen/auth/login.dart';
import 'package:kashpay_pos/app/screen/history.dart';
import 'package:kashpay_pos/app/screen/landing.dart';
import 'package:kashpay_pos/app/screen/loader.dart';
import 'package:kashpay_pos/app/screen/nav.dart';
import 'package:kashpay_pos/app/screen/print-manager.dart';
import 'package:kashpay_pos/app/screen/profile/transaction_pin/change-pin.dart';
import 'package:kashpay_pos/app/screen/profile/personal_details.dart';
import 'package:kashpay_pos/app/screen/profile/profile.dart';
import 'package:kashpay_pos/app/screen/profile/transaction_pin/pin_screen.dart';
import 'package:kashpay_pos/app/screen/service/airtime.dart';
import 'package:kashpay_pos/app/screen/service/all-services.dart';
import 'package:kashpay_pos/app/screen/service/betting.dart';
import 'package:kashpay_pos/app/screen/service/cable-tv.dart';
import 'package:kashpay_pos/app/screen/service/cashout.dart';
import 'package:kashpay_pos/app/screen/service/confirm-transaction.dart';
import 'package:kashpay_pos/app/screen/service/data.dart';
import 'package:kashpay_pos/app/screen/service/electricity.dart';
import 'package:kashpay_pos/app/screen/service/transfer.dart';
import 'package:kashpay_pos/app/screen/transaction-detail.dart';
import 'package:kashpay_pos/app/screen/app_update.dart';
import 'package:kashpay_pos/app/utils/app.dart';
import 'package:kashpay_pos/app/model/transaction.dart';
import 'package:kashpay_pos/app/model/update_info.dart';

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

  GoRoute(path: '/history', builder: (context, state) => const HistoryScreen()),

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

  // Services
  GoRoute(path: '/services', builder: (context, state) => const AllServicesScreen()),
  GoRoute(path: '/airtime', builder: (context, state) => const AirtimeScreen()),
  GoRoute(path: '/data', builder: (context, state) => const InternetDataScreen()),
  GoRoute(path: '/cable-tv', builder: (context, state) => const CableTvScreen()),
  GoRoute(path: '/electricity', builder: (context, state) => const ElectricityScreen()),
  GoRoute(path: '/betting', builder: (context, state) => const BettingScreen()),
  GoRoute(path: '/transfer', builder: (context, state) => const TransferScreen()),
  GoRoute(path: '/confirm-transaction', builder: (context, state) => const ConfirmTransaction()),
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
