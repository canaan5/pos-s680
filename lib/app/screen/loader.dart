import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:kashpay_pos/app/prefs.dart';
import 'package:kashpay_pos/app/provider/user.dart';
import 'package:kashpay_pos/app/utils/app-colors.dart';
import 'package:kashpay_pos/app/utils/app.dart';
import 'package:kashpay_pos/app/utils/asset.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

import '../provider/app-update.dart';

/// Cashbridge Business splash. Mirrors the business app: the Cashbridge logo
/// mark animates (fade + scale) over the primary50 peach background, then the
/// existing [setup] routing decides whether to show onboarding or hand off to
/// the activation screen.
class LoaderScreen extends ConsumerStatefulWidget {
  const LoaderScreen({super.key});

  @override
  LoaderScreenState createState() => LoaderScreenState();
}

class LoaderScreenState extends ConsumerState<LoaderScreen>
    with WidgetsBindingObserver, SingleTickerProviderStateMixin {

  FlutterSecureStorage storage = const FlutterSecureStorage();
  Timer? hourTimer;
  DateTime? lastPausedTime;

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.0, 0.5, curve: Curves.easeIn),
      ),
    );
    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.3, 1.0, curve: Curves.elasticOut),
      ),
    );
    _animationController.forward();

    ref.read(appUpdateProvider.notifier);
    setup();
  }

  // Setup method is called once during initialization
  setup() async {

    await Future.delayed(const Duration(seconds: 3));
    if (!mounted) return;

    bool firstTime = Prefs.getBool(Prefs.firstTime, def: true);

    if (firstTime) {
      context.go('/landing');
      return;
    }

    // Reinstate any cached terminal record, then hand off to the activation
    // screen, which silently re-authenticates with the stored device secret
    // (and pulls keys + opens the realtime channel) or shows the activation
    // code form if this terminal has not been activated yet.
    await ref.read(userProvider.notifier).setUser();
    if (mounted) context.go('/activate');
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _animationController.dispose();
    hourTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    // Status bar + hardware bottom bar match the peach background.
    AppUtil.setBarColor(colorType: 'white', colorCode: primaryColour[1]);

    return Scaffold(
      backgroundColor: primaryColour[1],
      body: Center(
        child: AnimatedBuilder(
          animation: _animationController,
          builder: (context, child) {
            return Opacity(
              opacity: _fadeAnimation.value,
              child: Transform.scale(
                scale: _scaleAnimation.value,
                child: child,
              ),
            );
          },
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SvgPicture.asset(
                Asset.cashbridgeLogoIcon,
                width: 10.w,
                fit: BoxFit.contain,
              ),
              SizedBox(width: 3.w),
              Text(
                'Cashbridge Business',
                style: TextStyle(
                  fontFamily: 'ClashDisplay',
                  fontSize: 22.sp,
                  fontWeight: FontWeight.w500,
                  color: primaryColour[10],
                  letterSpacing: -0.48,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
