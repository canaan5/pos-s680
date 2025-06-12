import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:kashpay_pos/app/provider/user.dart';
import 'package:kashpay_pos/app/utils/app.dart';
import 'package:kashpay_pos/app/utils/app-colors.dart';
import 'package:kashpay_pos/app/utils/asset.dart';
import 'package:kashpay_pos/app/widget/button.dart';
import 'package:url_launcher/url_launcher_string.dart';


class GetStartedScreen extends ConsumerStatefulWidget {
  const GetStartedScreen({Key? key, this.isNew = true}) : super(key: key);

  final bool isNew;

  @override
  GetStartedState createState() => GetStartedState();
}

class GetStartedState extends ConsumerState<GetStartedScreen> {


  @override
  Widget build(BuildContext context) {

    AppUtil.setBarColor(colorType: 'white');

    return Scaffold(
      backgroundColor: Colors.white,
      body: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [

              Gap(3.h),

              GestureDetector(
                onTap: () => context.push('/landing'),
                child: Align(alignment: Alignment.centerLeft, child: SvgPicture.asset(Asset.x))
              ),

              Gap(3.h),

              Align(
                alignment: Alignment.centerLeft,
                child: Text('Requirements', textAlign: TextAlign.left, style: GoogleFonts.manrope(
                  fontSize: 23.sp, color: darkColor, fontWeight: FontWeight.bold
                )),
              ),



              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text("In a circular release by CBN on December 1, 2023.\nIt is now required for all existing wallet/account to have a BVN linked to it and all new wallet/account must be opened using BVN and/or NIN.\nTo learn more about this, please tap on the link below.\n", style: GoogleFonts.manrope(
                      color: errorColour
                    )),

                    GestureDetector(
                      onTap: () async => await launchUrlString("https://www.cbn.gov.ng/out/2023/psmd/circular%20on%20tier%201%20wallets%20&%20accounts,%20guidance%20note%20&%20profiling%20of%20customers'%20accounts%20&%20wallets.pdf"),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Container(
                          padding: EdgeInsets.symmetric(vertical: 4, horizontal: 10),
                          decoration: BoxDecoration(
                            color: warningColour[1],
                            borderRadius: BorderRadius.circular(7)
                          ),
                          child: Text("Read more...", style: GoogleFonts.manrope(
                            fontWeight: FontWeight.bold
                          ))
                        ),
                      ),
                    )
                  ],
                ),
              ),

              Gap(2.h),

              Align(
                child: Button(
                  onPressed: () async {

                    if ( widget.isNew ) {
                      return context.go('/signup');
                    } else {
                      return context.go('/upgrade');
                    }
                  },
                  text: widget.isNew ? 'Continue' : 'Upgrade',
                ),
              ),

              Gap(1.h),

            ],
          ),
        ),
      ),
    );
  }
}
