import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:intl/intl.dart';
import 'package:kashpay_pos/app/contract/i_user_facade.dart';
import 'package:kashpay_pos/app/di/service_locator.dart';
import 'package:kashpay_pos/app/model/wallet-transaction.dart';
import 'package:kashpay_pos/app/provider/app.dart';
import 'package:kashpay_pos/app/utils/app-colors.dart';
import 'package:kashpay_pos/app/utils/app-dialog.dart';
import 'package:kashpay_pos/app/utils/app.dart';
import 'package:kashpay_pos/app/widget/app-nav-bar.dart';
import 'package:kashpay_pos/app/widget/wallet-transaction-list.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:toastification/toastification.dart';


class WalletHistoryScreen extends ConsumerStatefulWidget {
  const WalletHistoryScreen({Key? key}) : super(key: key);

  @override
  WalletHistoryState createState() => WalletHistoryState();
}

class WalletHistoryState extends ConsumerState<WalletHistoryScreen> {
  
  final cFormatter = NumberFormat.simpleCurrency(name: 'NGN', decimalDigits: 0);

  bool isLoading = true;
  bool hasMore = true;
  int perPage = 25;
  int page = 0;
  List<WalletTransactionModel> transactions = [];

  @override
  void initState() {
    super.initState();
  }

  Future<void> _getHistory({bool isRefresh = false}) async {

    setState(() {
      isLoading = true;
    });

    await getIt<IUserFacade>().walletHistory(queries: {'page': page.toString(), 'perPage': perPage.toString()}).then((response) {response
        .fold(
            (failure) {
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
      backgroundColor: app.theme == ThemeMode.light ? bgColour : darkColor,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => _getHistory(isRefresh: true),
          child: Column(
            children: [

            AppNavBar(
                title: 'Wallet History',
                colour: app.theme == ThemeMode.light ? darkColor : Colors.white
              ),

              Gap(1.h),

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
                        child: WalletTransactionList(transactions: transactions, loadMore: () {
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
