import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kashpay_pos/app/dto/beneficiary.dart';
import 'package:kashpay_pos/app/provider/app.dart';
import 'package:kashpay_pos/app/utils/app-colors.dart';
import 'package:kashpay_pos/app/utils/app.dart';
import 'package:kashpay_pos/app/utils/asset.dart';
import 'package:kashpay_pos/app/utils/utils.dart';
import 'package:responsive_sizer/responsive_sizer.dart';


class BeneficiariesWidget extends ConsumerStatefulWidget {
  const BeneficiariesWidget({super.key, required this.service, required this.beneficiaries, required this.onSelect});

  final String service;
  final List<BeneficiaryDto> beneficiaries;
  final Function onSelect;

  @override
  MyState createState() => MyState();
}

class MyState extends ConsumerState<BeneficiariesWidget> {

  List<BeneficiaryDto> beneficiaries = [];

  @override
  void initState() {
    beneficiaries = widget.beneficiaries;

    super.initState();
  }
  
  @override
  Widget build(BuildContext context) {

    final app = ref.watch(appProvider.notifier);
    AppUtil.setBarColor(colorCode: bgColour, type: 'all');

    return Column(
      children: [

        Container(
          color: ref.read(appProvider.notifier).isDark() ? darkColor : Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: TextField(
            textInputAction: TextInputAction.done,
            keyboardType: TextInputType.text,
            style: TextStyle(color: app.isDark() ? bgColour : darkColor),
            onChanged: (value) async {
              setState(() {
                beneficiaries = widget.beneficiaries.where((beneficiary) => beneficiary.name.toLowerCase().contains(value.toLowerCase()) || beneficiary.accountNo.toLowerCase().contains(value.toLowerCase()) || beneficiary.bank.toLowerCase().contains(value.toLowerCase())).toList();
              });
            },
            decoration: InputDecoration(
              fillColor: Colors.transparent,
              hintText: 'Search beneficiaries',
              prefixIcon: Padding(
                padding: const EdgeInsets.all(13),
                child: SvgPicture.asset(Asset.search)
              ),
            ),
          ),
        ),

        Gap(3.h),


        if ( widget.service.toLowerCase() == 'transfer')
          Expanded(
            child: ListView.builder(
              itemCount: beneficiaries.length,
              itemBuilder: (ctx, i) {
                BeneficiaryDto beneficiary = beneficiaries[i];

                return ListTile(
                  onTap: () {
                    widget.onSelect(i);
                    context.pop();
                  },
                  title: Text(beneficiary.name, style: GoogleFonts.inter(
                      color: app.isDark() ? bgColour : const Color(0xFF010101), fontWeight: FontWeight.w600, fontSize: 14.sp
                  )),
                  tileColor: app.isDark() ? primaryColour[9] : Colors.white,
                  subtitle: Text('${beneficiary.accountNo}: ${beneficiary.provider}', style: GoogleFonts.inter(
                      color: darkColor[4], fontWeight: FontWeight.w400, fontSize: 12.sp
                  )),
                  trailing: const Icon(Icons.chevron_right, color: Color(0xFFA7A7A8)),
                  leading: CircleAvatar(
                    backgroundColor: primaryColour,
                    child: Center(
                      child: Text(getNameAbbrev2(beneficiary.name), style: GoogleFonts.inter(
                          color: Colors.white, fontSize: 15.sp, fontWeight: FontWeight.w600
                      )),
                    ),
                  ),
                );
              },
            ),
          ),


        if ( widget.service.toLowerCase() != 'transfer')
          Expanded(
            child: GridView.builder(
              itemCount: beneficiaries.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                // mainAxisExtent: 13.h
              ),
              itemBuilder: (ctx, i) {
                BeneficiaryDto beneficiary = beneficiaries[i];

                return GestureDetector(
                  onTap: () {
                    context.pop();
                    widget.onSelect(i);
                  },
                  child: Column(
                    children: [

                      SizedBox(
                        width: 15.w, height: 15.w,
                        child: CircleAvatar(
                          backgroundColor: Colors.white,
                          backgroundImage: AssetImage('assets/images/bills/${beneficiary.provider.toLowerCase()}.webp'),
                        ),
                      ),

                      Gap(1.h),

                      Text(beneficiary.accountNo, style: GoogleFonts.inter(
                          color: ref.read(appProvider.notifier).isDark() ? bgColour : const Color(0xFF010101), fontSize: 13.sp, fontWeight: FontWeight.w600
                      ))
                    ],
                  ),
                );
              },
            ),
          ),

        Gap(.5.h),
      ],
    );
  }
}
