import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:kashpay_pos/app/contract/i_user_facade.dart';
import 'package:kashpay_pos/app/di/service_locator.dart';
import 'package:kashpay_pos/app/dto/kyc.dart';
import 'package:kashpay_pos/app/provider/app.dart';
import 'package:kashpay_pos/app/provider/loading.dart';
import 'package:kashpay_pos/app/provider/user.dart';
import 'package:kashpay_pos/app/screen/kyc/upgrade.dart';
import 'package:kashpay_pos/app/utils/app-colors.dart';
import 'package:kashpay_pos/app/utils/app-dialog.dart';
import 'package:kashpay_pos/app/utils/app.dart';
import 'package:kashpay_pos/app/widget/app-nav-bar.dart';
import 'package:kashpay_pos/app/widget/button.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:toastification/toastification.dart';


class KycScreen extends ConsumerStatefulWidget {
  const KycScreen({Key? key}) : super(key: key);

  @override
  KycState createState() => KycState();
}

class KycState extends ConsumerState<KycScreen> {
  final cFormatter = NumberFormat.simpleCurrency(name: 'NGN', decimalDigits: 0);

  List<KycDto> kycList = [];

  @override
  void initState() {
    super.initState();

    Future.delayed(const Duration(milliseconds: 100), () => _fetchKyc());
  }

  Future<void> _fetchKyc() async {

    ref.read(loadingProvider.notifier).show(context, 'Fetching kyc, Please wait...');

    await getIt<IUserFacade>().kyc().then((response) {
      response.fold((failure) {
        ref.read(loadingProvider.notifier).hide(context);

        failure.map(
            serverError: (e) {
              AppDialog.showToast(context, ToastificationType.error, e.message);
            },
            apiFailure: (e) {
              AppDialog.showToast(context, ToastificationType.error, e.message!);
            }
        );
      }, (data) {
        ref.read(loadingProvider.notifier).hide(context);

        setState(() {
          kycList = data;
        });
      });
    });
  }



  @override
  Widget build(BuildContext context) {

    final user = ref.read(userProvider);
    final app = ref.watch(appProvider.notifier);

    if ( app.isDark() ) {
      AppUtil.setBarColor(colorType: 'dark');
    }
    else {
      AppUtil.setBarColor(colorType: 'light');
    }

    return Scaffold(
      backgroundColor: app.isDark() ? darkColor : bgColour,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => _fetchKyc(),
          child: Column(
            children: [

              AppNavBar(title: 'KYC', colour: app.isDark() ? bgColour : darkColor),


              if ( kycList.isEmpty )
                Expanded(
                  child: Center(child: Text('Nothing to display', style: GoogleFonts.manrope(
                      fontSize: 16.sp, color: darkColor[4], fontWeight: FontWeight.w500
                  ))),
                ),

              if ( kycList.isNotEmpty )
                Expanded(
                child: Container(
                  width: 100.w,
                  height: 100.h,
                  padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
                  child: ListView(
                    children: [

                      for ( KycDto kyc in kycList )
                        Card(
                        // color: kyc.tier == user.level ? primaryColour[1] : Colors.white,

                        margin: EdgeInsets.only(bottom: 2.h),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [

                              Row(
                                children: [
                                  Expanded(
                                    child: Text(kyc.name, style: GoogleFonts.manrope(
                                        fontSize: 17.sp, color: app.isDark() ? bgColour : darkColor, fontWeight: FontWeight.w600
                                    )),
                                  ),

                                  if ( user.level == kyc.tier )
                                    Container(
                                      padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 10),
                                      decoration: BoxDecoration(
                                          color: successColour,
                                          borderRadius: BorderRadius.circular(4)
                                      ),
                                      child: Text('ACTIVE', style: GoogleFonts.manrope(
                                          fontSize: 14.sp, color: successColour[1], fontWeight: FontWeight.w600
                                      )),
                                    )
                                ],
                              ),

                              Gap(3.h),

                              Text('Benefits', style: GoogleFonts.manrope(
                                  fontSize: 16.sp, color: darkColor[4], fontWeight: FontWeight.w500
                              )),

                              Text(kyc.benefits, style: GoogleFonts.manrope(
                                  fontSize: 16.sp, color: app.isDark() ? bgColour : darkColor, fontWeight: FontWeight.w500
                              )),

                              Gap(2.h),

                              Container(
                                padding: EdgeInsets.symmetric(vertical: 15, horizontal: 5.w),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10),
                                  color: app.isDark() ? primaryColour[11] : bgColour,
                                  border: Border.all(
                                    color: app.isDark() ? primaryColour[8] as Color : primaryColour[2] as Color,
                                    style: BorderStyle.solid,
                                    strokeAlign: 1
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text('Single Credit', style: GoogleFonts.manrope(
                                                  fontSize: 14.sp, color: darkColor[4]
                                              )),

                                              Text(cFormatter.format(kyc.singleCredit), style: GoogleFonts.inter(
                                                  fontSize: 16.sp, color: app.isDark() ? bgColour : darkColor, fontWeight: FontWeight.w500
                                              ))
                                            ],
                                          ),
                                        ),


                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.end,
                                            children: [
                                              Text('Single Debit', style: GoogleFonts.manrope(
                                                  fontSize: 14.sp, color: darkColor[4]
                                              )),

                                              Text(cFormatter.format(kyc.singleDebit), style: GoogleFonts.inter(
                                                  fontSize: 16.sp, color: app.isDark() ? bgColour : darkColor, fontWeight: FontWeight.w500
                                              ))
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),

                                    Gap(1.h),

                                    Row(
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text('Daily Limit', style: GoogleFonts.manrope(
                                                  fontSize: 14.sp, color: darkColor[4]
                                              )),

                                              Text(cFormatter.format(kyc.dailyLimit), style: GoogleFonts.inter(
                                                  fontSize: 16.sp, color: app.isDark() ? bgColour : darkColor, fontWeight: FontWeight.w500
                                              ))
                                            ],
                                          ),
                                        ),


                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.end,
                                            children: [
                                              Text('Max Balance', style: GoogleFonts.manrope(
                                                  fontSize: 14.sp, color: darkColor[4]
                                              )),

                                              Text(cFormatter.format(kyc.maxBalance), style: GoogleFonts.inter(
                                                  fontSize: 16.sp, color: app.isDark() ? bgColour : darkColor, fontWeight: FontWeight.w500
                                              ))
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),


                              Gap(3.h),

                              Text('Requirements', style: GoogleFonts.manrope(
                                  fontSize: 16.sp, color: darkColor[4], fontWeight: FontWeight.w500
                              )),

                              // Gap(1.h),
                              Text(kyc.requirements, style: GoogleFonts.manrope(
                                  fontSize: 16.sp, color: app.isDark() ? bgColour : darkColor, fontWeight: FontWeight.w500
                              )),

                              if ( int.parse(kyc.tier) == int.parse(user.level) + 1)
                                Container(
                                  margin: EdgeInsets.only(top: 2.h),
                                  alignment: Alignment.center,
                                  child: Button(
                                    onPressed: () => Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (BuildContext context) {
                                          return KycUpgradeScreen(kyc: kyc);
                                        },
                                      ),
                                    ),
                                    text: "Upgrade Now",
                                    colour: app.isDark() ? secondaryColour : primaryColour,
                                  ),
                                )
                            ],
                          ),
                        ),
                      )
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
