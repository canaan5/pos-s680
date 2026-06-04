import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kashpay_pos/app/provider/app.dart';
import 'package:kashpay_pos/app/utils/app-colors.dart';
import 'package:kashpay_pos/app/utils/app.dart';
import 'package:kashpay_pos/app/utils/asset.dart';
import 'package:kashpay_pos/app/widget/button.dart';
import 'package:responsive_sizer/responsive_sizer.dart';


class LandingScreen extends ConsumerStatefulWidget {
  const LandingScreen({super.key});

  @override
  ConsumerState createState() => _OnBoardingScreenState();
}

class _OnBoardingScreenState extends ConsumerState<LandingScreen> {
  int currentPage = 0;
  Timer? _timer;

  PageController sliderController = PageController(initialPage: 0, keepPage: false);

  List<Map<String, dynamic>> slides = [
    {
      'title': 'Managing Money is Easy with Cashbridge Business',
      'info': 'Your finance work starts here. We are here to help you track and speed up your transaction flow.',
      'icon': 'assets/images/slides/slide1.webp'
    },
    {
      'title': 'Airtime with amazing cashback',
      'info': 'Buy Airtime for your self, friends & family with ease',
      'icon': 'assets/images/slides/slide1.webp'
    },
    {
      'title': 'Pay Bills with Ease',
      'info': "We offer a wide range of bills payment with the best service fee out there",
      'icon': 'assets/images/slides/slide1.webp'
    },
    {
      'title': 'Send & Receive Money like never before',
      'info': 'Send money to anyone and receive money from anyone in any bank',
      'icon': 'assets/images/slides/slide1.webp'
    }
  ];

  @override
  void initState() {
    super.initState();

    _timer = Timer.periodic(const Duration(seconds: 5), (Timer timer) {
      if (currentPage < 4) {
        currentPage++;
      } else {
        currentPage = 0;
      }

      sliderController.animateToPage(
        currentPage,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeIn,
      );
    });
  }

  @override
  void dispose() {
    super.dispose();
    _timer?.cancel();
  }


  @override
  Widget build(BuildContext context) {

    final app = ref.read(appProvider.notifier);

    if ( app.isLight() ) {
      AppUtil.setBarColor(colorType: 'white');
    }
    else {
      AppUtil.setBarColor(colorType: 'dark');
    }

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Column(
            children: [
              Expanded(
                child: PageView.builder(
                  onPageChanged: (value) {
                    setState(() {
                      currentPage = value;
                    });
                  },
                  controller: sliderController,
                  itemCount: slides.length,
                  itemBuilder: (context, index) {

                    Map<String, dynamic> item = slides[index];

                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 15),
                      child: Column(
                        children: [

                          Gap(4.h),

                          Image.asset(app.isLight() ? Asset.logo : Asset.logoWhite, width: 35.w),

                          Gap(4.h),

                          Expanded(
                            child: Image.asset(item['icon'], width: 80.w),
                          ),

                          Gap(4.h),

                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 2.h),
                            child: Text(item['title'], textAlign: TextAlign.center, style: GoogleFonts.manrope(
                                color: app.isLight() ? darkColor : bgColour, fontSize: 22.sp, fontWeight: FontWeight.bold, height: 1.5
                            )),
                          ),

                          Gap(1.h),

                          Text(item['info'], textAlign: TextAlign.center, style: GoogleFonts.manrope(
                              color: app.isLight() ? darkColor[5] : darkColor[4], fontSize: 17.sp
                          )),
                        ],
                      ),
                    );
                  },
                ),
              ),

              Gap(3.h),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: List.generate(
                  slides.length,
                      (index) => AppUtil.slideIndicator(index: index, currentPage: currentPage),
                ),
              ),

              Gap(5.h),

              Padding(
                padding: EdgeInsets.symmetric(horizontal: 7.w),
                child: Button(
                    onPressed: () => context.go('/activate'),
                    text: "Activate"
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
