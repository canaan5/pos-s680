import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:kashpay_pos/app/contract/i_user_facade.dart';
import 'package:kashpay_pos/app/di/service_locator.dart';
import 'package:kashpay_pos/app/provider/activity.dart';
import 'package:kashpay_pos/app/provider/app.dart';
import 'package:kashpay_pos/app/utils/app-colors.dart';
import 'package:kashpay_pos/app/utils/app-dialog.dart';
import 'package:kashpay_pos/app/utils/app.dart';
import 'package:kashpay_pos/app/utils/asset.dart';
import 'package:kashpay_pos/app/utils/ui.dart';
import 'package:kashpay_pos/app/widget/activity-chart.dart';
import 'package:kashpay_pos/app/widget/wallet-transaction-list.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:toastification/toastification.dart';


class ActivityScreen extends ConsumerStatefulWidget {
  const ActivityScreen({super.key});

  @override
  ActivityState createState() => ActivityState();
}

class ActivityState extends ConsumerState<ActivityScreen> {

  final cFormatter = NumberFormat.simpleCurrency(name: 'NGN', decimalDigits: 2);
  TextEditingController amountCtrl = TextEditingController();

  // bool firstLoading = true;
  bool loading = false;

  @override
  void initState() {
    super.initState();

    Future.delayed(const Duration(milliseconds: 5), () => ref.read(activityProvider.notifier).onLoading(true));

    _setup();
  }

  Future<void> _setup() async {
    Future.delayed(const Duration(milliseconds: 20), () async {
      if ( !await Permission.notification.status.isGranted ) {
        await Permission.notification.request();
      }
    });

    await Future.delayed(const Duration(milliseconds: 10));

    _getActivities();
  }

  Future<void> _getActivities() async {
    setState(() {
      loading = true;
    });

    String filter = ref.watch(activityProvider).filter.toLowerCase().replaceAll(' ', '-');

    await getIt<IUserFacade>().wallet(queries: {'filter': filter}).then((response) {
      response.fold((failure) {

          setState(() {
            loading = false;
          });

          failure.map(serverError: (e) {
            AppDialog.showToast(context, ToastificationType.error, e.message);
          },
          apiFailure: (e) {
            AppDialog.showToast(context, ToastificationType.error, e.message!);
          });
    }, (res) {

        ref.read(activityProvider.notifier).onDashboard(res);

        setState(() {
          loading = false;
        });

        Future.delayed(const Duration(milliseconds: 20), () => ref.read(activityProvider.notifier).onLoading(false));
    }
    );
    });
  }


  @override
  Widget build(BuildContext context) {
    final app = ref.watch(appProvider);
    final activity = ref.watch(activityProvider);

    if ( app.theme == ThemeMode.light ) {
      AppUtil.setBarColor(colorType: 'white');
    }
    else {
      AppUtil.setBarColor(colorType: 'dark');
    }

    List<Map> services = UIUtil.services().sublist(0, 4);
    services.add({'title': 'More', 'icon': Asset.more, 'link': '/', 'colour': primaryColour});

    return Scaffold(
      backgroundColor: app.theme == ThemeMode.light ? bgColour : darkColor,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => _getActivities(),
          child: Container(
            width: 100.w,
            height: 100.h,
            // color: app.theme == ThemeMode.light ? Colors.white : primaryColour[9],
            padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                Gap(3.h),

                if ( activity.loading )
                  const AspectRatio(
                    aspectRatio: 1.03,
                    child: SpinKitSpinningLines(
                      color: secondaryColour,
                      size: 30.0,
                    ),
                  ),

                if ( !activity.loading )
                  ActivityChartWidget(
                    filter: () => _getActivities(),
                  ),

                Gap(3.h),

                Row(
                  children: [
                    Expanded(
                        child: Text('History', style: GoogleFonts.manrope(
                            color: app.theme == ThemeMode.light ? darkColor[7] : darkColor[2], fontWeight: FontWeight.w900, fontSize: 17.sp
                        ))
                    ),

                    GestureDetector(
                      onTap: () => context.push('/wallet-history'),
                      child: Text('See all', style: GoogleFonts.manrope(
                          color: tertiaryColour, fontSize: 16.sp
                      )),
                    )
                  ],
                ),

                Gap(1.h),

                Expanded(
                    child: WalletTransactionList(transactions: activity.transactions, hideDateGroup: true, loadMore: () {})
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
