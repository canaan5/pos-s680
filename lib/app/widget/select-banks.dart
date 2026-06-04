import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:kashpay_pos/app/dto/bank_list.dart';
import 'package:kashpay_pos/app/provider/app.dart';
import 'package:kashpay_pos/app/provider/payment.dart';
import 'package:kashpay_pos/app/utils/app.dart';
import 'package:kashpay_pos/app/utils/app-colors.dart';
import 'package:kashpay_pos/app/utils/asset.dart';


class SelectBanksWidget extends ConsumerStatefulWidget {
  const SelectBanksWidget({Key? key, required this.banks, required this.onSelect}) : super(key: key);

  final List<BankListDto> banks;
  final Function onSelect;

  @override
  MyState createState() => MyState();
}

class MyState extends ConsumerState<SelectBanksWidget> {

  List<BankListDto> banks = [];

  @override
  void initState() {
    banks = widget.banks;

    super.initState();
  }
  
  @override
  Widget build(BuildContext context) {

    AppUtil.setBarColor(colorCode: bgColour, type: 'all');
    final app = ref.watch(appProvider.notifier);

    return Column(
      children: [

        Container(
          color: ref.read(appProvider.notifier).isDark() ? primaryColour[11] : Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: TextField(
            textInputAction: TextInputAction.done,
            keyboardType: TextInputType.text,
            style: TextStyle(color: app.isDark() ? bgColour : darkColor),
            onChanged: (value) async {
              setState(() {
                banks = widget.banks.where((bank) => bank.name.toLowerCase().contains(value.toLowerCase())).toList();
              });
            },
            decoration: InputDecoration(
              fillColor: Colors.transparent,
              hintText: 'Search for a bank',
              prefixIcon: Padding(
                padding: const EdgeInsets.all(13),
                child: SvgPicture.asset(Asset.search)
              ),
            ),
          ),
        ),

        Gap(2.h),

        Expanded(
          child: ListView.builder(
            itemCount: banks.length,
            itemBuilder: (ctx, i) {
              BankListDto bank = banks[i];

              return ListTile(
                tileColor: Colors.white,
                title: Text(bank.name, style: GoogleFonts.inter(
                    fontSize: 15.sp, fontWeight: FontWeight.w500, color: const Color(0xFF010101)
                )),
                trailing: const Icon(Icons.chevron_right, color: Color(0xFFA7A7A8)),
                onTap: () {
                  ref.read(paymentProvider.notifier).onBankCode(bank.code);
                  ref.read(paymentProvider.notifier).onBankName(bank.name);
                  context.pop();
                  widget.onSelect();
                },
              );
            },
          ),
        ),

        Gap(.5.h),
      ],
    );
  }
}
