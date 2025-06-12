import 'package:change_case/change_case.dart';
import 'package:easy_infinite_pagination/easy_infinite_pagination.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:flutter_svg/svg.dart';
import 'package:gap/gap.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:kashpay_pos/app/model/wallet-transaction.dart';
import 'package:kashpay_pos/app/provider/app.dart';
import 'package:kashpay_pos/app/screen/wallet-transaction-detail.dart';
import 'package:kashpay_pos/app/utils/app-colors.dart';
import 'package:kashpay_pos/app/utils/asset.dart';
import 'package:responsive_sizer/responsive_sizer.dart';


class WalletTransactionList extends ConsumerStatefulWidget {

  const WalletTransactionList({super.key, required this.transactions, required this.loadMore, this.hideDateGroup = false, this.hasMore = false, this.isLoading = false});

  final List<WalletTransactionModel> transactions;
  final bool hideDateGroup;
  final bool hasMore;
  final bool isLoading;
  final VoidCallback loadMore;

  @override
  TransactionListState createState() => TransactionListState();
}

class TransactionListState extends ConsumerState<WalletTransactionList> {

  var cFormatter = NumberFormat.simpleCurrency(name: 'NGN', decimalDigits: 0);


  @override
  Widget build(BuildContext context) {

    final app = ref.watch(appProvider);

    return InfiniteListView(
      delegate: PaginationDelegate(
        itemCount: widget.transactions.length,
        onFetchData: () {
          if ( widget.hasMore ) widget.loadMore();
        },
        fetchDataOnStart: true,
        isLoading: widget.isLoading,
        itemBuilder: (ctx, index) {

          bool sameDate = true;
          WalletTransactionModel current = widget.transactions[index];

          final DateTime date = DateTime.parse(current.createdAt);

          String dateString = date.formatDate();
          if (date.isSameDate(DateTime.now()) ) {
            dateString = 'Today';
          }
          if (date.isSameDate(DateTime.now().subtract(const Duration(days: 1))) ) {
            dateString = 'Yesterday';
          }

          if (index == 0) {
            sameDate = false;
          }
          else {
            final DateTime prevDate = DateTime.parse(widget.transactions[index - 1].createdAt);
            sameDate = date.isSameDate(prevDate);
          }

          if (index == 0 || !(sameDate)) {
            return Column(
              children: [
                if ( !widget.hideDateGroup )
                  Align(
                    alignment: Alignment.centerRight,
                    child: Text(dateString, style: GoogleFonts.manrope(
                        fontSize: 14.sp, color: darkColor[4], fontWeight: FontWeight.w500
                    )),
                  ),

                Container(
                  margin: const EdgeInsets.only(bottom: 15),
                  decoration: BoxDecoration(
                      color: app.theme == ThemeMode.light ? Colors.white : darkColor[9],
                      borderRadius: BorderRadius.circular(15)
                  ),
                  child: ListTile(
                    tileColor: app.theme == ThemeMode.light ? Colors.white : darkColor[9],
                    title: _title(widget.transactions[index]),
                    subtitle: _subtitle(widget.transactions[index]),
                    leading: _leading(widget.transactions[index]),
                    trailing: _trailing(widget.transactions[index]),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)
                    ),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (BuildContext context) {
                          return WalletTransactionDetail(transaction: widget.transactions[index]);
                        },
                      ),
                    ),
                  ),
                )
              ],
            );
          }
          else {
            return Container(
              margin: const EdgeInsets.only(bottom: 15),
              decoration: BoxDecoration(
                  color: app.theme == ThemeMode.light ? Colors.white : darkColor[9],
                  borderRadius: BorderRadius.circular(15)
              ),
              child: ListTile(
                tileColor: app.theme == ThemeMode.light ? Colors.white : darkColor[9],
                title: _title(widget.transactions[index]),
                subtitle: _subtitle(widget.transactions[index]),
                leading: _leading(widget.transactions[index]),
                trailing: _trailing(widget.transactions[index]),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)
                ),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (BuildContext context) {
                      return WalletTransactionDetail(transaction: widget.transactions[index]);
                    },
                  ),
                ),
              ),
            );
          }
        },
        firstPageNoItemsBuilder: (ctx) => Center(
          child: Text('There is not transaction to display\npull to refresh', textAlign: TextAlign.center, style: GoogleFonts.manrope(color: darkColor[4])),
        ),
        firstPageLoadingBuilder: (ctx) => const SpinKitSpinningLines(
          color: secondaryColour,
          size: 30.0,
        ),
        loadMoreLoadingBuilder: (ctx) => widget.hasMore ? const SpinKitSpinningLines(
          color: secondaryColour,
          size: 30.0,
        ) : const SizedBox.shrink()
      ),
    );
  }

  Widget _title(WalletTransactionModel transaction) {
    String service = transaction.service;
    String title = service;

    title = title.toCapitalCase();

    return Text(title, overflow: TextOverflow.ellipsis, style: GoogleFonts.manrope(
      fontSize: 16.sp, fontWeight: FontWeight.w600, color: ref.watch(appProvider).theme == ThemeMode.light ? darkColor : darkColor[3]
    ));
  }

  Widget _subtitle(WalletTransactionModel transaction) {
    String date = DateFormat('h:mm a - y-MM-dd').format(DateTime.parse(transaction.createdAt));
    return Text(date, style: GoogleFonts.manrope(
        fontSize: 13.sp, color: ref.watch(appProvider).theme == ThemeMode.light ? darkColor[5] : darkColor[5]
    ));
  }

  Widget _leading(WalletTransactionModel transaction) {
    return Container(
      padding: EdgeInsets.all(2.5.w),
      child: SvgPicture.asset(transaction.action == 'CREDIT' ? Asset.credit : Asset.debit, width: 6.w),
    );
  }

  Widget _trailing(WalletTransactionModel transaction) {
    String symbol = '-';
    if ( transaction.action == 'CREDIT' ) {
      symbol = '+';
    }

    Color? colour = errorColour;
    if ( transaction.action == "CREDIT" ) {
      colour = successColour;
    }

    String info = transaction.type.toUpperCase();

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text("$symbol${cFormatter.format(transaction.amount)}", style: GoogleFonts.inter(
          fontSize: 15.sp,  fontWeight: FontWeight.w700, color: colour
        )),

        const Gap(5),


        Text(info, style: GoogleFonts.manrope(
            fontSize: 13.sp, color: ref.watch(appProvider).theme == ThemeMode.light ? darkColor[8] : darkColor[5]
        )),

      ],
    );
  }
}

const String dateFormatter = 'MMMM dd, y';
extension DateHelper on DateTime {

  String formatDate() {
    final formatter = DateFormat(dateFormatter);
    return formatter.format(this);
  }
  bool isSameDate(DateTime other) {
    return year == other.year && month == other.month && day == other.day;
  }
}
