import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:kashpay_pos/app/contract/i_user_facade.dart';
import 'package:kashpay_pos/app/di/service_locator.dart';
import 'package:kashpay_pos/app/model/transaction.dart';
import 'package:kashpay_pos/app/provider/app.dart';
import 'package:kashpay_pos/app/utils/app-colors.dart';
import 'package:kashpay_pos/app/utils/app-dialog.dart';
import 'package:kashpay_pos/app/utils/app.dart';
import 'package:kashpay_pos/app/widget/transaction-list.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:toastification/toastification.dart';


class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({Key? key}) : super(key: key);

  @override
  HistoryState createState() => HistoryState();
}

class HistoryState extends ConsumerState<HistoryScreen> {

  final cFormatter = NumberFormat.simpleCurrency(name: 'NGN', decimalDigits: 0);

  bool isLoading = true;
  bool hasMore = true;
  int perPage = 25;
  int page = 1;
  List<TransactionModel> transactions = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _getHistory(isRefresh: true));
  }

  Future<void> _getHistory({bool isRefresh = false}) async {

    // ref.read(loadingProvider.notifier).show(context, 'Please wait...');
    setState(() {
      if ( isRefresh ) {
        page = 1;
      }
      isLoading = true;
    });

    await getIt<IUserFacade>().history(queries: {'page': page.toString(), 'perPage': perPage.toString()}).then((response) {response
        .fold(
            (failure) {

          // ref.read(loadingProvider.notifier).hide(context);
          setState(() {
            isLoading = false;
          });

          failure.map(
              serverError: (e) {
                AppDialog.showToast(context, ToastificationType.error, e.message);
              },
              apiFailure: (e) {
                AppDialog.showToast(context, ToastificationType.error, e.message!);
              }
          );
        }, (data) {
      // ref.read(loadingProvider.notifier).hide(context);


      setState(() {
        if ( isRefresh ) {
          transactions = data;
        }
        else {
          transactions.addAll(data);
        }

        isLoading = false;

        if ( data.length >= perPage ) {
          hasMore = true;
        }
        else {
          hasMore = false;
        }
      });
    }
    );
    });
  }

  @override
  Widget build(BuildContext context) {

    final app = ref.read(appProvider);

    if ( app.theme == ThemeMode.light ) {
      AppUtil.setBarColor(colorCode: Colors.white);
    }
    else {
      AppUtil.setBarColor(colorType: 'white', colorCode: darkColor, type: 'all');
    }

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => _getHistory(isRefresh: true),
          child: Column(
            children: [

              // Business-style page header (ClashDisplay), shown as a tab so no
              // back affordance.
              Padding(
                padding: EdgeInsets.fromLTRB(5.w, 2.h, 5.w, 1.h),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Transaction History',
                    style: TextStyle(
                      fontFamily: 'ClashDisplay',
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.48,
                      color: app.theme == ThemeMode.light
                          ? const Color(0xFF010101)
                          : darkColor[2],
                    ),
                  ),
                ),
              ),

              Expanded(
                child: Container(
                  width: 100.w,
                  height: 100.h,
                  padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                          child: TransactionList(transactions: transactions, loadMore: () {
                            setState(() {
                              page += 1;
                            });
                            Future.delayed(const Duration(milliseconds: 200), () => _getHistory());
                          }, hasMore: hasMore, isLoading: isLoading)
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

}
