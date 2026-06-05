import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kashpay_pos/app/utils/app-colors.dart';
import 'package:kashpay_pos/app/utils/app.dart';
import 'package:kashpay_pos/app/utils/asset.dart';
import 'package:kashpay_pos/app/widget/button.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

/// Cashbridge Business onboarding. Ports the business app look: a top progress
/// bar, swipeable illustration slides in rounded peach cards, ClashDisplay
/// titles, and the gradient primary button. "Activate" hands off to the
/// device-activation flow.
class LandingScreen extends ConsumerStatefulWidget {
  const LandingScreen({super.key});

  @override
  ConsumerState createState() => _OnBoardingScreenState();
}

class _OnBoardingScreenState extends ConsumerState<LandingScreen> {
  int currentPage = 0;

  final PageController sliderController =
      PageController(initialPage: 0, keepPage: false);

  final List<Map<String, String>> slides = [
    {
      'title': 'Send & receive money instantly',
      'info':
          'Move money to any bank, anytime, with zero delays — right from your terminal.',
      'image': Asset.onboardingTransfers,
    },
    {
      'title': 'Accept payments with ease',
      'info':
          'Collect card and transfer payments and keep every transaction in one place.',
      'image': Asset.onboardingCards,
    },
    {
      'title': 'Pay bills in seconds',
      'info':
          'Airtime, data, power and more — handle all your daily payments effortlessly.',
      'image': Asset.onboardingBills,
    },
  ];

  @override
  void dispose() {
    sliderController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    // Status bar + hardware bottom bar match the white background.
    AppUtil.setBarColor(colorType: 'white', colorCode: Colors.white);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Gap(2.h),

            // ── Progress bar ──
            _buildProgressBar(),

            Gap(3.h),

            // ── Slides ──
            Expanded(
              child: PageView.builder(
                controller: sliderController,
                itemCount: slides.length,
                onPageChanged: (value) => setState(() => currentPage = value),
                itemBuilder: (context, index) {
                  final item = slides[index];
                  return Padding(
                    padding: EdgeInsets.symmetric(horizontal: 5.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item['title']!,
                          style: TextStyle(
                            fontFamily: 'ClashDisplay',
                            fontSize: 22.sp,
                            fontWeight: FontWeight.w700,
                            color: tertiaryColour, // deep teal, brand secondary
                            height: 1.2,
                            letterSpacing: -0.48,
                          ),
                        ),
                        Gap(1.h),
                        Text(
                          item['info']!,
                          style: GoogleFonts.manrope(
                            fontSize: 15.sp,
                            color: darkColor[6],
                            height: 1.5,
                          ),
                        ),
                        Gap(3.h),
                        Expanded(
                          child: Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: primaryColour[1],
                              borderRadius: BorderRadius.circular(24),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(24),
                              child: Image.asset(
                                item['image']!,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                        ),
                        Gap(3.h),
                      ],
                    ),
                  );
                },
              ),
            ),

            // ── Activate button ──
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 5.w),
              child: Button(
                onPressed: () => context.go('/activate'),
                text: "Activate",
              ),
            ),

            Gap(2.h),
          ],
        ),
      ),
    );
  }

  /// Top progress bar: peach track, primary fill that grows with each slide.
  Widget _buildProgressBar() {
    final double progress = (currentPage + 1) / slides.length;
    return Container(
      width: double.infinity,
      height: 0.6.h,
      color: primaryColour[1],
      child: Align(
        alignment: Alignment.centerLeft,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          width: MediaQuery.of(context).size.width * progress,
          decoration: const BoxDecoration(
            color: primaryColour,
            borderRadius: BorderRadius.horizontal(
              right: Radius.circular(12),
            ),
          ),
        ),
      ),
    );
  }
}
