import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:simple_shadow/simple_shadow.dart';
import 'package:kashpay_pos/app/model/transaction.dart';
import 'package:kashpay_pos/app/screen/transaction-detail.dart';
import 'package:kashpay_pos/app/utils/app.dart';
import 'package:kashpay_pos/app/utils/app-colors.dart';
import 'package:kashpay_pos/app/utils/asset.dart';
import 'package:recase/recase.dart';


class RecentTransactions extends ConsumerStatefulWidget {

  const RecentTransactions({super.key, required this.transactions, this.onTap});

  final List<TransactionModel> transactions;
  final Function? onTap;

  @override
  RecentTransactionsState createState() => RecentTransactionsState();
}

class RecentTransactionsState extends ConsumerState<RecentTransactions> {

  var cFormatter = NumberFormat.simpleCurrency(name: 'NGN', decimalDigits: 0);


  @override
  Widget build(BuildContext context) {

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        Text('Select from recent transaction', style: GoogleFonts.manrope(
            fontSize: 16.sp, color: darkColor[3], fontWeight: FontWeight.w600
        )),

        Gap(1.h),

        Expanded(
          child: ListView.builder(
            itemCount: widget.transactions.length,
            scrollDirection: Axis.horizontal,
            itemBuilder: (ctx, index) {

              TransactionModel transaction = widget.transactions[index];

              return InkWell(
                onTap: () => widget.onTap!(transaction),
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 5),
                  child: Column(
                    children: [

                      SimpleShadow(
                        opacity: 0.2,
                        color: darkColor,
                        offset: const Offset(1, 2),
                        sigma: 2,
                        child: CircleAvatar(
                          backgroundImage: AssetImage('assets/images/bills/${transaction.provider.toLowerCase()}.webp'),
                        ),
                      ),

                      Gap(.5.h),

                      Expanded(
                        child: Text(transaction.recipient, style: GoogleFonts.manrope(
                          fontSize: 14.sp, color: darkColor[2]
                        )),
                      )
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

}
