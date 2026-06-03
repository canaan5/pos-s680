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
import 'package:kashpay_pos/app/screen/notification.dart';
import 'package:kashpay_pos/app/screen/print-manager.dart';
import 'package:kashpay_pos/app/screen/profile/admin_pin/admin-pin.dart';
import 'package:kashpay_pos/app/screen/profile/admin_pin/change-admin-pin.dart';
import 'package:kashpay_pos/app/screen/profile/admin_pin/create-pin.dart';
import 'package:kashpay_pos/app/screen/profile/transaction_pin/change-pin.dart';
import 'package:kashpay_pos/app/screen/profile/personal_details.dart';
import 'package:kashpay_pos/app/screen/profile/profile.dart';
import 'package:kashpay_pos/app/screen/profile/transaction_pin/pin_screen.dart';
import 'package:kashpay_pos/app/screen/service/airtime.dart';
import 'package:kashpay_pos/app/screen/service/betting.dart';
import 'package:kashpay_pos/app/screen/service/cable-tv.dart';
import 'package:kashpay_pos/app/screen/service/cashout.dart';
import 'package:kashpay_pos/app/screen/service/confirm-transaction.dart';
import 'package:kashpay_pos/app/screen/service/data.dart';
import 'package:kashpay_pos/app/screen/service/electricity.dart';
import 'package:kashpay_pos/app/screen/service/transfer.dart';
import 'package:kashpay_pos/app/screen/transaction-detail.dart';
import 'package:kashpay_pos/app/utils/app.dart';
import 'package:kashpay_pos/app/model/transaction.dart';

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

  GoRoute(path: '/notification', builder: (context, state) => const NotificationScreen()),
  GoRoute(path: '/history', builder: (context, state) => const HistoryScreen()),

  // Transaction Pin (local app gating)
  GoRoute(path: '/pin', builder: (context, state) => const PinScreen()),
  GoRoute(path: '/admin-pin', builder: (context, state) => const AdminPinScreen()),
  GoRoute(path: '/pin/change-pin', builder: (context, state) => const ChangePinScreen()),
  GoRoute(path: '/admin/create-pin', builder: (context, state) => const CreateAdminPin()),
  GoRoute(path: '/admin/change-pin', builder: (context, state) => const ChangeAdminPin()),

  // Profile
  GoRoute(path: '/profile', builder: (context, state) => const ProfileScreen()),
  GoRoute(path: '/print-manager', builder: (context, state) => const PrintManagerScreen()),
  GoRoute(path: '/profile/personal_details', builder: (context, state) => const PersonalDetailsScreen()),

  // Services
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
