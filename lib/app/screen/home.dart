import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:kashpay_pos/app/contract/i_user_facade.dart';
import 'package:kashpay_pos/app/di/service_locator.dart';
import 'package:kashpay_pos/app/model/transaction.dart';
import 'package:kashpay_pos/app/prefs.dart';
import 'package:kashpay_pos/app/provider/payment.dart';
import 'package:kashpay_pos/app/provider/user.dart';
import 'package:kashpay_pos/app/screen/transaction-detail.dart';
import 'package:kashpay_pos/app/utils/app-colors.dart';
import 'package:kashpay_pos/app/utils/app-dialog.dart';
import 'package:kashpay_pos/app/utils/app.dart';
import 'package:kashpay_pos/app/utils/asset.dart';
import 'package:kashpay_pos/app/widget/services.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:toastification/toastification.dart';

import '../env.dart';
import '../provider/loading.dart';
import '../widget/app-update.dart';
import '../widget/custom-alert.dart';

// ─── Home palette (mirrors the business app's dashboard) ───
const Color _kGradientTop = Color(0xFF82230A); // primary800
const Color _kGradientBottom = Color(0xFFF2F2F2); // neutral25
const Color _kQuickActionBg = Color(0xFFA44830);
const Color _kBannerBg = Color(0xFF0F172A);
const Color _kTileBg = Color(0xFFF7F7F7); // neutral15
const Color _kInk = Color(0xFF010101); // neutralDefault
const Color _kAccent = Color(0xFF8C6200); // accent800

const String _kDisplay = 'ClashDisplay';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  HomeState createState() => HomeState();
}

class HomeState extends ConsumerState<HomeScreen>
    with AutomaticKeepAliveClientMixin {
  final cFormatter = NumberFormat('#,##0.00');

  bool loading = false;
  bool _balanceHidden = false;
  int? updateCount;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();

    _initializeState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _showDialog();
    });

    _setup();
  }

  void _initializeState() {
    updateCount = Prefs.getInt(Prefs.updateCount);
  }

  void _showDialog() async {
    Set<int> mySet = await Prefs.loadSet(Prefs.mySet);

    if (updateCount != null) {
      if (updateCount! == ENV.autoUpdateCount) {
        appDownload(forceUpdate: true);
      } else if (!mySet.contains(updateCount)) {
        mySet.add(updateCount!);
        Prefs.saveSet(Prefs.mySet, mySet);
        _dialog(updateCount!);
      }
    }
  }

  Future<void> _setup() async {
    Future.delayed(const Duration(milliseconds: 20), () async {
      if (!await Permission.notification.status.isGranted) {
        await Permission.notification.request();
      }
    });

    await Future.delayed(const Duration(milliseconds: 10));

    _getDashboard();
  }

  Future<void> _getDashboard() async {
    if (!mounted) return;

    try {
      // Refresh keys when dashboard is loaded (backup/refresh mechanism)
      ref.read(userProvider.notifier).keyDownload(ref, background: true);

      // Pull the latest transactions into user state so the history card below
      // renders them; the card watches userProvider and rebuilds on arrival.
      ref.read(userProvider.notifier).loadTransactions();

      if (mounted) {
        setState(() {
          loading = true;
        });
      }

      // Terminal identity (/me) + owning-business wallet balance (/balance)
      // together replace the legacy /dashboard payload.
      final meRes = await getIt<IUserFacade>().me();
      if (!mounted) return;

      meRes.fold(
        (failure) {
          if (mounted) {
            setState(() {
              loading = false;
            });
          }

          failure.map(
            serverError: (e) {
              if (mounted) {
                AppDialog.showToast(
                  context,
                  ToastificationType.error,
                  e.message,
                );
              }
            },
            apiFailure: (e) {
              if (mounted) {
                AppDialog.showToast(
                  context,
                  ToastificationType.error,
                  e.message!,
                );
              }
            },
          );
        },
        (success) {
          if (mounted) {
            setState(() {
              loading = false;
            });
            ref
                .read(userProvider.notifier)
                .onTerminal(
                  (success['data'] ?? success) as Map<String, dynamic>,
                );
          }
        },
      );

      final balRes = await getIt<IUserFacade>().balance();
      if (!mounted) return;
      balRes.fold((failure) {}, (success) {
        ref
            .read(userProvider.notifier)
            .applyBalance((success['data'] ?? success) as Map<String, dynamic>);
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          loading = false;
        });
        AppDialog.showToast(
          context,
          ToastificationType.error,
          'An unexpected error occurred',
        );
      }
    }
  }

  Future<void> appDownload({bool forceUpdate = false}) async {
    if (!mounted) return;

    try {
      if (!forceUpdate && mounted) {
        ref
            .read(loadingProvider.notifier)
            .show(context, 'Checking for update...');
      }

      final packageInfo = await PackageInfo.fromPlatform();
      final version = packageInfo.version;

      final response = await getIt<IUserFacade>().appUpdate(version: version);

      if (!mounted) return;

      response.fold(
        (failure) {
          if (!forceUpdate && mounted) {
            ref.read(loadingProvider.notifier).hide(context);
          }
          // Silently handle failures for app updates
        },
        (data) async {
          if (!forceUpdate && mounted) {
            ref.read(loadingProvider.notifier).hide(context);
          }

          if (mounted) {
            AppDialog.showToast(
              context,
              ToastificationType.success,
              data['message'],
            );

            if (data['success'] == true) {
              AppDialog.openBottomSheet(
                context,
                "App Update",
                height: 40,
                canUpdateApp: true,
                AppUpdate(
                  data: data['data'],
                  version: version,
                  forceUpdate: true,
                ),
              );
            }
          }
        },
      );
    } catch (e) {
      if (!forceUpdate && mounted) {
        ref.read(loadingProvider.notifier).hide(context);
      }
      // Silently handle exceptions for app updates
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // Required for AutomaticKeepAliveClientMixin

    final user = ref.watch(userProvider);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        body: Stack(
          children: [
            const Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: [0.40547, 0.7175],
                    colors: [_kGradientTop, _kGradientBottom],
                  ),
                ),
              ),
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: MediaQuery.of(context).size.height * 0.42,
              child: IgnorePointer(
                child: Image.asset(
                  'assets/patterns/busines-home-bg-pattern.png',
                  fit: BoxFit.cover,
                  alignment: Alignment.center,
                ),
              ),
            ),
            SafeArea(
              bottom: false,
              child: RefreshIndicator(
                color: primaryColour,
                onRefresh: _getDashboard,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.only(bottom: 28),
                  child: Column(
                    children: [
                      _header(user),
                      const SizedBox(height: 22),
                      _balanceBlock(user),
                      const SizedBox(height: 26),
                      _quickActions(),
                      const SizedBox(height: 16),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Column(
                          children: [
                            _accountBanner(user),
                            const SizedBox(height: 12),
                            _servicesCard(),
                            const SizedBox(height: 12),
                            _transactionsCard(user),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Header ───
  Widget _header(dynamic user) {
    final name = (user.businessName as String).isNotEmpty
        ? user.businessName as String
        : 'Cashbridge Business';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(
        children: [
          ClipOval(
            child: Image.asset(
              Asset.avatar,
              width: 32,
              height: 32,
              fit: BoxFit.cover,
            ),
          ),
          const Spacer(),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 200),
            child: Text(
              name,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: _kDisplay,
                fontSize: 15,
                fontWeight: FontWeight.w500,
                letterSpacing: -0.2,
                color: Colors.white,
              ),
            ),
          ),
          const Spacer(),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => context.push('/notification'),
            child: SvgPicture.asset(
              Asset.notification,
              width: 26,
              height: 26,
              colorFilter: const ColorFilter.mode(
                Colors.white,
                BlendMode.srcIn,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Balance ───
  Widget _balanceBlock(dynamic user) {
    return Column(
      children: [
        const Text(
          'ACCOUNT BALANCE',
          style: TextStyle(
            fontFamily: _kDisplay,
            fontSize: 10,
            fontWeight: FontWeight.w500,
            letterSpacing: 1.0,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Padding(
              padding: EdgeInsets.only(bottom: 4),
              child: Text(
                '₦',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.32,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(width: 4),
            if (loading)
              const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            else
              Text(
                _balanceHidden
                    ? '••••'
                    : cFormatter.format(user.balance as double),
                style: const TextStyle(
                  fontFamily: _kDisplay,
                  fontSize: 32,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.48,
                  color: Colors.white,
                ),
              ),
            const SizedBox(width: 6),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => setState(() => _balanceHidden = !_balanceHidden),
              child: SvgPicture.asset(
                Asset.eyeOff,
                width: 18,
                height: 18,
                colorFilter: const ColorFilter.mode(
                  Colors.white,
                  BlendMode.srcIn,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ─── Quick Actions ───
  Widget _quickActions() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _actionTile(
            label: 'Cashout',
            icon: Asset.cashout,
            onTap: () => _goService('Cashout', 'cashoutwithdrawal', '/cashout'),
          ),
          _actionTile(
            label: 'Transfer',
            icon: Asset.send,
            onTap: () => _goService('Transfer', 'banktransfer', '/transfer'),
          ),
          _actionTile(
            label: 'Airtime',
            icon: Asset.call,
            onTap: () => _goService('Airtime', 'airtime', '/airtime'),
          ),
          _actionTile(
            label: 'Pay Bills',
            icon: Asset.bills,
            onTap: _openServicesSheet,
          ),
        ],
      ),
    );
  }

  Widget _actionTile({
    required String label,
    required String icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 64,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: const BoxDecoration(
                color: _kQuickActionBg,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: SvgPicture.asset(
                icon,
                width: 24,
                height: 24,
                colorFilter: const ColorFilter.mode(
                  Colors.white,
                  BlendMode.srcIn,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Account banner (wallet account number) ───
  Widget _accountBanner(dynamic user) {
    final accountNumber = (user.accountNumber as String).isNotEmpty
        ? user.accountNumber as String
        : '— — — — — — — — — —';
    final bank = (user.bank as String).isNotEmpty
        ? user.bank as String
        : 'Cashbridge MFB';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: _kBannerBg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Account number',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w400,
                    letterSpacing: 0.4,
                    color: Color(0xFFB5B7BD),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  accountNumber,
                  style: const TextStyle(
                    fontFamily: _kDisplay,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.0,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  bank,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: Color(0xFFE7E8EA),
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _copyAccount(user.accountNumber as String),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: SvgPicture.asset(
                Asset.copy,
                width: 18,
                height: 18,
                colorFilter: const ColorFilter.mode(
                  Colors.white,
                  BlendMode.srcIn,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Services card ───
  Widget _servicesCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Services',
            style: TextStyle(
              fontFamily: _kDisplay,
              fontSize: 14,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.2,
              color: _kInk,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _serviceCard(
                label: 'Data',
                icon: Asset.internet,
                tint: primaryColour,
                onTap: () => _goService('Data', 'internetdata', '/data'),
              ),
              const SizedBox(width: 8),
              _serviceCard(
                label: 'Power',
                icon: Asset.bulb,
                tint: secondaryColour,
                onTap: () => _goService('Power', 'electricity', '/electricity'),
              ),
              const SizedBox(width: 8),
              _serviceCard(
                label: 'TV',
                icon: Asset.tv,
                tint: errorColour,
                onTap: () => _goService('TV', 'cabletv', '/cable-tv'),
              ),
              const SizedBox(width: 8),
              _serviceCard(
                label: 'More',
                icon: Asset.more,
                tint: darkColor[6]!,
                onTap: _openServicesSheet,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _serviceCard({
    required String label,
    required String icon,
    required Color tint,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          height: 84,
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: _kTileBg,
            borderRadius: BorderRadius.circular(15),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SvgPicture.asset(
                icon,
                width: 24,
                height: 24,
                colorFilter: ColorFilter.mode(tint, BlendMode.srcIn),
              ),
              const SizedBox(height: 7),
              Text(
                label,
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: _kInk,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─── Transaction history ───
  Widget _transactionsCard(dynamic user) {
    final List<TransactionModel> transactions = (user.transactions as List)
        .cast<TransactionModel>();
    final recent = transactions.take(5).toList();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Transaction History',
                style: TextStyle(
                  fontFamily: _kDisplay,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.2,
                  color: _kInk,
                ),
              ),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => context.push('/history'),
                child: const Text(
                  'view all',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: _kAccent,
                    decoration: TextDecoration.underline,
                    decorationColor: _kAccent,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (loading && recent.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (recent.isEmpty)
            _emptyHistory()
          else
            for (int i = 0; i < recent.length; i++) ...[
              if (i > 0)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Divider(
                    color: Color(0xFFF2F2F2),
                    height: 1,
                    thickness: 1,
                  ),
                ),
              _txRow(recent[i]),
            ],
        ],
      ),
    );
  }

  Widget _emptyHistory() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 18),
      child: Column(
        children: [
          SvgPicture.asset(
            Asset.history,
            width: 34,
            height: 34,
            colorFilter: const ColorFilter.mode(
              Color(0xFFA7A7A8),
              BlendMode.srcIn,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'No transactions yet',
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w400,
              color: const Color(0xFF7C7C7D),
            ),
          ),
        ],
      ),
    );
  }

  Widget _txRow(TransactionModel tx) {
    final amountFmt = NumberFormat.simpleCurrency(
      name: 'NGN',
      decimalDigits: 0,
    );

    Color amountColour = errorColour;
    if (tx.status.toUpperCase() == 'SUCCESSFUL') {
      amountColour = successColour;
    } else if (tx.status.toUpperCase() == 'PENDING') {
      amountColour = warningColour[7]!;
    }

    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => TransactionDetail(transaction: tx)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 40,
            height: 40,
            child:
                AppUtil.serviceIcons(ref)[tx.service.slug] ??
                Container(
                  decoration: BoxDecoration(
                    color: _kTileBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _txTitle(tx),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF131503),
                  ),
                ),
                Text(
                  tx.service.name.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFFC3C3C3),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                amountFmt.format(tx.amount),
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: amountColour,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                _shortTime(tx.createdAt),
                style: GoogleFonts.inter(
                  fontSize: 10,
                  fontWeight: FontWeight.w400,
                  color: const Color(0xFFC3C3C3),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _txTitle(TransactionModel tx) {
    final slug = tx.service.slug.toLowerCase();
    String title = tx.service.name;

    if (slug == 'banktransfer' ||
        slug == 'transfer' ||
        slug == 'fundinginbound') {
      title = tx.accountName.isNotEmpty ? tx.accountName : title;
    } else if (['airtime', 'internetdata', 'internet-data'].contains(slug)) {
      title = tx.recipient.isNotEmpty ? tx.recipient : title;
    } else if (['electricity', 'cabletv', 'power', 'tv'].contains(slug)) {
      title = tx.accountName.isNotEmpty
          ? tx.accountName
          : (tx.recipient.isNotEmpty ? tx.recipient : title);
    }

    return title;
  }

  String _shortTime(String iso) {
    try {
      return DateFormat(
        'h:mma',
      ).format(DateTime.parse(iso).toLocal()).toLowerCase();
    } catch (_) {
      return '';
    }
  }

  // ─── Navigation helpers ───
  void _goService(String title, String slug, String link) {
    ref.invalidate(paymentProvider);
    ref.read(paymentProvider.notifier).onService(title, slug);
    context.push(link);
  }

  void _openServicesSheet() {
    AppDialog.openBottomSheet(
      context,
      'All Services',
      const ServicesWidget(),
      height: 50,
    );
  }

  void _copyAccount(String accountNumber) {
    if (accountNumber.isEmpty) return;
    Clipboard.setData(ClipboardData(text: accountNumber));
    AppDialog.showToast(
      context,
      ToastificationType.success,
      'Account number copied',
    );
  }

  @override
  void dispose() {
    super.dispose();
  }

  void _dialog(int count) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => CustomAlert(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const SizedBox(height: 15),
              const Text(
                'App Update',
                style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
              ),
              const SizedBox(height: 25),
              const Center(
                child: Text(
                  'Upgrade to the latest version to enjoy unlimited access',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14),
                ),
              ),
              const SizedBox(height: 28),
              Row(
                children: [
                  if (count < 5) ...[
                    Expanded(
                      child: TextButton(
                        onPressed: () => context.pop(),
                        style: TextButton.styleFrom(
                          backgroundColor: secondaryColour,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),
                        child: Text(
                          'Remind Later',
                          style: GoogleFonts.inter(
                            color: Colors.white,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: TextButton(
                      onPressed: () => {context.pop(), appDownload()},
                      style: TextButton.styleFrom(
                        backgroundColor: primaryColour,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      child: Text(
                        'Upgrade',
                        style: GoogleFonts.inter(
                          color: Colors.white,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
            ],
          ),
        ),
      ),
    );
  }
}
