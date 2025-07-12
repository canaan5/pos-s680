import 'package:go_router/go_router.dart';
import 'package:kashpay_pos/app/screen/auth/enable-biometry.dart';
import 'package:kashpay_pos/app/screen/auth/get-started.dart';
import 'package:kashpay_pos/app/screen/auth/login.dart';
import 'package:kashpay_pos/app/screen/auth/register/link-account.dart';
import 'package:kashpay_pos/app/screen/auth/register/password.dart';
import 'package:kashpay_pos/app/screen/auth/register/pin-setup.dart';
import 'package:kashpay_pos/app/screen/auth/register/signup.dart';
import 'package:kashpay_pos/app/screen/auth/register/signup2.dart';
import 'package:kashpay_pos/app/screen/auth/register/verify-account.dart';
import 'package:kashpay_pos/app/screen/auth/reset-password.dart';
import 'package:kashpay_pos/app/screen/history.dart';
import 'package:kashpay_pos/app/screen/kyc/kyc.dart';
import 'package:kashpay_pos/app/screen/landing.dart';
import 'package:kashpay_pos/app/screen/loader.dart';
import 'package:kashpay_pos/app/screen/nav.dart';
import 'package:kashpay_pos/app/screen/notification.dart';
import 'package:kashpay_pos/app/screen/print-manager.dart';
import 'package:kashpay_pos/app/screen/profile/admin_pin/admin-pin.dart';
import 'package:kashpay_pos/app/screen/profile/admin_pin/change-admin-pin.dart';
import 'package:kashpay_pos/app/screen/profile/admin_pin/create-pin.dart';
import 'package:kashpay_pos/app/screen/profile/change-password.dart';
import 'package:kashpay_pos/app/screen/profile/transaction_pin/change-pin.dart';
import 'package:kashpay_pos/app/screen/profile/personal_details.dart';
import 'package:kashpay_pos/app/screen/profile/profile.dart';
import 'package:kashpay_pos/app/screen/profile/transaction_pin/pin_screen.dart';
import 'package:kashpay_pos/app/screen/profile/transaction_pin/reset_pin.dart';
import 'package:kashpay_pos/app/screen/profile/update-profile.dart';
import 'package:kashpay_pos/app/screen/service/airtime.dart';
import 'package:kashpay_pos/app/screen/service/betting.dart';
import 'package:kashpay_pos/app/screen/service/cable-tv.dart';
import 'package:kashpay_pos/app/screen/service/cashout.dart';
import 'package:kashpay_pos/app/screen/service/confirm-transaction.dart';
import 'package:kashpay_pos/app/screen/service/data.dart';
import 'package:kashpay_pos/app/screen/service/electricity.dart';
import 'package:kashpay_pos/app/screen/service/transfer.dart';
import 'package:kashpay_pos/app/screen/monitoring/network_monitoring.dart';
import 'package:kashpay_pos/app/screen/monitoring/service_monitoring.dart';
import 'package:kashpay_pos/app/screen/transaction-detail.dart';
import 'package:kashpay_pos/app/screen/wallet-history.dart';
import 'package:kashpay_pos/app/utils/app.dart';
import 'package:kashpay_pos/app/model/transaction.dart';

final GoRouter router = GoRouter(routes: [
  GoRoute(path: "/", builder: (context, state) => const AppNavScreen()),
  GoRoute(path: '/loader', builder: (context, state) => const LoaderScreen()),
  GoRoute(path: '/landing', builder: (context, state) => const LandingScreen()),
  GoRoute(path: '/get-started', builder: (context, state) => const GetStartedScreen()),
  // GoRoute(path: '/upgrade', builder: (context, state) => const AccountUpgradeScreen()),
  GoRoute(path: '/signup', builder: (context, state) => const SignupScreen()),
  GoRoute(path: '/link-account', builder: (context, state) => const LinkAccountScreen()),
  GoRoute(path: '/signup/signup2', builder: (context, state) => const Signup2Screen()),
  GoRoute(path: '/signup/password', builder: (context, state) => const SignupPasswordScreen()),
  GoRoute(path: '/signup/verify', builder: (context, state) => const VerifyAccountScreen()),
  GoRoute(path: '/pin-setup', builder: (context, state) => const PinSetupScreen()),
  GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
  GoRoute(path: '/reset-password', builder: (context, state) => const ResetPasswordScreen()),
  GoRoute(path: '/enable-biometry', builder: (context, state) => const EnableBiometryScreen()),

  GoRoute(path: '/notification', builder: (context, state) => const NotificationScreen()),
  GoRoute(path: '/history', builder: (context, state) => const HistoryScreen()),
  GoRoute(path: '/wallet-history', builder: (context, state) => const WalletHistoryScreen()),

  // Transaction Pin
  GoRoute(path: '/pin', builder: (context, state) => const PinScreen()),
  GoRoute(path: '/admin-pin', builder: (context, state) => const AdminPinScreen()),
  GoRoute(path: '/pin/change-pin', builder: (context, state) => const ChangePinScreen()),
  GoRoute(path: '/admin/create-pin', builder: (context, state) => const CreateAdminPin()),
  GoRoute(path: '/admin/change-pin', builder: (context, state) => const ChangeAdminPin()),
  GoRoute(path: '/pin/reset-pin', builder: (context, state) => const ResetPinScreen()),

  // Profile
  GoRoute(path: '/profile', builder: (context, state) => const ProfileScreen()),
  GoRoute(path: '/print-manager', builder: (context, state) => const PrintManagerScreen()),
  GoRoute(path: '/profile/personal_details', builder: (context, state) => const PersonalDetailsScreen()),
  GoRoute(path: '/profile/edit', builder: (context, state) => const ProfileEditScreen()),
  GoRoute(path: '/profile/change-password', builder: (context, state) => const ChangePasswordScreen()),
  GoRoute(path: '/profile/change-pin', builder: (context, state) => const ChangePinScreen()),

  // KYC
  GoRoute(path: '/kyc', builder: (context, state) => const KycScreen()),

  // Services
  GoRoute(path: '/airtime', builder: (context, state) => const AirtimeScreen()),
  GoRoute(path: '/data', builder: (context, state) => const InternetDataScreen()),
  GoRoute(path: '/cable-tv', builder: (context, state) => const CableTvScreen()),
  GoRoute(path: '/electricity', builder: (context, state) => const ElectricityScreen()),
  GoRoute(path: '/betting', builder: (context, state) => const BettingScreen()),
  GoRoute(path: '/transfer', builder: (context, state) => const TransferScreen()),
  GoRoute(path: '/confirm-transaction', builder: (context, state) => const ConfirmTransaction()),
  GoRoute(path: '/cashout', builder: (context, state) => const Cashout()),

  // Monitoring
  GoRoute(path: '/service-monitoring', builder: (context, state) => const ServiceMonitoringScreen()),
  GoRoute(path: '/network-monitoring', builder: (context, state) => const NetworkMonitoringScreen()),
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
