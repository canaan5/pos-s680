import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:kashpay_pos/app/contract/i_user_facade.dart';
import 'package:kashpay_pos/app/di/service_locator.dart';
import 'package:kashpay_pos/app/prefs.dart';
import 'package:kashpay_pos/app/provider/app.dart';
import 'package:kashpay_pos/app/provider/user.dart';
import 'package:kashpay_pos/app/utils/app-colors.dart';
import 'package:kashpay_pos/app/utils/app-dialog.dart';
import 'package:kashpay_pos/app/utils/app.dart';
import 'package:kashpay_pos/app/utils/asset.dart';
import 'package:kashpay_pos/app/utils/ui.dart';
import 'package:kashpay_pos/app/widget/pin-input.dart';
import 'package:kashpay_pos/app/widget/service_item.dart';
import 'package:kashpay_pos/app/widget/transaction-list.dart';
import 'package:kashpay_pos/app/widget/wallet_card.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:toastification/toastification.dart';

import '../env.dart';
import '../provider/loading.dart';
import '../widget/app-update.dart';
import '../widget/custom-alert.dart';


class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  HomeState createState() => HomeState();
}

class HomeState extends ConsumerState<HomeScreen> with AutomaticKeepAliveClientMixin {

  final cFormatter = NumberFormat.simpleCurrency(name: 'NGN', decimalDigits: 2);
  late final TextEditingController amountCtrl;

  bool balanceHidden = false;
  bool loading = false;
  int? updateCount;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    amountCtrl = TextEditingController();

    _initializeState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _showDialog();
    });

    _setup();
  }

  void _initializeState() {
    balanceHidden = Prefs.getBool(Prefs.balanceHidden);
    updateCount = Prefs.getInt(Prefs.updateCount);
  }

  void _showDialog() async{

    Set<int> mySet = await Prefs.loadSet(Prefs.mySet);

    if ( updateCount != null ) {
      if ( updateCount! == ENV.autoUpdateCount ){
         appDownload(forceUpdate: true);

      } else if ( !mySet.contains(updateCount) ) {

        mySet.add(updateCount!);

        Prefs.saveSet(Prefs.mySet, mySet);

       _dialog(updateCount!);
      }
    }
  }

  void toggleBalanceVisibility() {

    bool value = balanceHidden;

    if ( value ) {
      value = false;

      setState(() {
        balanceHidden = value;
      });

      Prefs.setBool(Prefs.balanceHidden, value);
    } else {
      AppDialog.openBottomSheet(context, "Input Admin PIN", PinInput(onInput: (pin) => authorizeCheck(pin)));
    }
  }

  void authorizeCheck(String pin) {
    var user = ref.watch(userProvider);

    if ( user.adminPin == pin ){
      Prefs.setBool(Prefs.balanceHidden, true);

      setState(() {
        balanceHidden = true;
      });
    } else{
      AppDialog.showToast(context, ToastificationType.error, 'You\'re not permitted to view this action');
    }
  }

  Future<void> _setup() async {
    Future.delayed(const Duration(milliseconds: 20), () async {
      if ( !await Permission.notification.status.isGranted ) {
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
                AppDialog.showToast(context, ToastificationType.error, e.message);
              }
            },
            apiFailure: (e) {
              if (mounted) {
                AppDialog.showToast(context, ToastificationType.error, e.message!);
              }
            }
          );
        },
        (success) {
          if (mounted) {
            setState(() {
              loading = false;
            });
            ref.read(userProvider.notifier).onTerminal((success['data'] ?? success) as Map<String, dynamic>);
          }
        }
      );

      final balRes = await getIt<IUserFacade>().balance();
      if (!mounted) return;
      balRes.fold(
        (failure) {},
        (success) {
          ref.read(userProvider.notifier).applyBalance((success['data'] ?? success) as Map<String, dynamic>);
        },
      );
    } catch (e) {
      if (mounted) {
        setState(() {
          loading = false;
        });
        AppDialog.showToast(context, ToastificationType.error, 'An unexpected error occurred');
      }
    }
  }

  Future<void> services() async {

    setState(() {
      loading = true;
    });

    // submit
    await getIt<IUserFacade>().services(deviceId: ref.watch(userProvider).serial).then((response) {response
        .fold(
            (failure) {
          ref.read(loadingProvider.notifier).hide(context);

          failure.map(
              serverError: (e) {
                AppDialog.showToast(context, ToastificationType.error, e.message);
              },
              apiFailure: (e) {

                if ( e.errors != null && e.errors!.isNotEmpty ) {
                  AppDialog.showToast(context, ToastificationType.error, e.errors![e.errors!.keys.first].join('.\n'), seconds: 7);
                }
                else {
                  AppDialog.showToast(context, ToastificationType.error, e.message!);
                }
              }
          );
        },
            (success) async {
          setState(() {
            loading = false;
          });

        }
    );
    });
  }

  Future<void> appDownload({bool forceUpdate = false}) async {
    if (!mounted) return;

    try {
      if (!forceUpdate && mounted) {
        ref.read(loadingProvider.notifier).show(context, 'Checking for update...');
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
            AppDialog.showToast(context, ToastificationType.success, data['message']);

            if (data['success'] == true) {
              AppDialog.openBottomSheet(
                context,
                "App Update",
                height: 40,
                canUpdateApp: true,
                AppUpdate(data: data['data'], version: version, forceUpdate: true)
              );
            }
          }
        }
      );
    } catch (e) {
      if (!forceUpdate && mounted) {
        ref.read(loadingProvider.notifier).hide(context);
      }
      // Silently handle exceptions for app updates
    }
  }

  @override
  void dispose() {
    amountCtrl.dispose();
    Prefs.setBool(Prefs.balanceHidden, balanceHidden);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // Required for AutomaticKeepAliveClientMixin

    final app = ref.watch(appProvider);
    final user = ref.watch(userProvider);

    _setStatusBarColor(app.theme);

    return SafeArea(
      child: Scaffold(
        body: RefreshIndicator(
          onRefresh: _getDashboard,
          child: Container(
            width: 100.w,
            height: 100.h,
            color: app.theme == ThemeMode.light ? Colors.white : darkColor,
            padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Gap(1.h),
                _buildWelcomeSection(app, user),
                Gap(2.h),
                _buildWalletCard(app, user),
                Gap(2.5.h),
                _buildServicesSection(app),
                Gap(3.h),
                _buildTransactionsHeader(app),
                Gap(1.h),
                _buildTransactionsList(user),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _setStatusBarColor(ThemeMode theme) {
    if (theme == ThemeMode.light) {
      AppUtil.setBarColor(colorType: 'white');
    } else {
      AppUtil.setBarColor(colorType: 'dark');
    }
  }

  Widget _buildWelcomeSection(app, user) {
    return Row(
      children: [
        Gap(1.h),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Hi, ${user.firstName}!',
                style: GoogleFonts.manrope(
                  fontSize: 17.sp,
                  color: app.theme == ThemeMode.light ? darkColor : darkColor[2],
                  fontWeight: FontWeight.bold,
                  height: 1.3
                )
              ),
              Text('How are you today?',
                style: GoogleFonts.manrope(
                  fontSize: 14.sp,
                  color: darkColor[5]
                )
              ),
            ],
          ),
        ),
        Gap(3.h),
        Semantics(
          label: 'Notifications',
          button: true,
          child: GestureDetector(
            onTap: () => context.push('/notification'),
            child: SvgPicture.asset(
              Asset.notification,
              colorFilter: ColorFilter.mode(
                app.theme == ThemeMode.light ? darkColor : (darkColor[2] ?? darkColor),
                BlendMode.srcIn
              )
            )
          ),
        ),
      ],
    );
  }

  Widget _buildWalletCard(app, user) {
    return WalletCard(
      user: user,
      balanceHidden: balanceHidden,
      loading: loading,
      onToggleBalance: toggleBalanceVisibility,
      onRefresh: _getDashboard,
    );
  }



  Widget _buildServicesSection(app) {
    // Cache services list to avoid recreating on every build
    final services = _getServicesWithMore();

    return Row(
      children: [
        for (Map service in services)
          Expanded(
            child: ServiceItem(service: service),
          )
      ],
    );
  }

  List<Map> _getServicesWithMore() {
    final services = UIUtil.services().sublist(0, 4);
    services.add({
      'title': 'More',
      'slug': 'more',
      'icon': Asset.more,
      'link': '/',
      'colour': darkColor[6]
    });
    return services;
  }

  Widget _buildTransactionsHeader(app) {
    return Text('Recent Transaction',
      style: GoogleFonts.manrope(
        color: app.theme == ThemeMode.light ? darkColor : darkColor[3],
        fontWeight: FontWeight.w700,
        fontSize: 17.sp
      )
    );
  }

  Widget _buildTransactionsList(user) {
    return Expanded(
      child: TransactionList(
        transactions: user.transactions,
        hideDateGroup: true,
        loadMore: () {}
      )
    );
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
              const Gap(15),
              const Text(
                'App Update',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 16,
                ),
              ),

              const Gap(25),

              const Center(
                child: Text(
                  'Upgrade to the latest version to enjoy unlimited access',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                  ),
                ),
              ),

              Gap(4.h),

             Row(
               children: [
                 if ( count < 5 )...[
                   Expanded(
                     child: TextButton(
                         onPressed: () => context.pop(),
                         style: TextButton.styleFrom(
                             backgroundColor: secondaryColour,
                             shape: RoundedRectangleBorder(
                               borderRadius: BorderRadius.circular(15),)),
                         child: Text('Remind Later',style: GoogleFonts.firaSans(
                             color: Colors.white,
                             fontSize: 18.sp))
                     ),
                   ),


                   Gap(2.h),
                 ],

                 Expanded(
                   child: TextButton(
                       onPressed: () => {
                         context.pop(),
                         appDownload()
                       },
                       style: TextButton.styleFrom(
                           backgroundColor: primaryColour,
                           shape: RoundedRectangleBorder(
                             borderRadius: BorderRadius.circular(15),)),
                       child: Text('Upgrade',style: GoogleFonts.firaSans(
                           color: Colors.white,
                           fontSize: 18.sp))
                   ),
                 ),
               ],
             ),

             Gap(2.h),
            ],
          ),
        ),
      ),
    );
  }
}
