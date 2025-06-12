import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kashpay_pos/app/provider/app.dart';
import 'package:kashpay_pos/app/provider/loading.dart';
import 'package:kashpay_pos/app/utils/app-colors.dart';
import 'package:kashpay_pos/app/utils/app.dart';
import 'package:kashpay_pos/app/widget/app-nav-bar.dart';

class NotificationScreen extends ConsumerStatefulWidget {
  const NotificationScreen({Key? key}) : super(key: key);

  @override
  NotificationState createState() => NotificationState();
}

class NotificationState extends ConsumerState<NotificationScreen> {

  List notifications = [];

  @override
  void initState() {
    super.initState();

    _setup();
  }

  Future<void> _setup() async {
    await Future.delayed(const Duration(milliseconds: 20));

    _getNotifications();
  }

  Future<void> _getNotifications() async {

    ref.read(loadingProvider.notifier).show(context, 'Please wait...');

    await Future.delayed(2.seconds);

    ref.read(loadingProvider.notifier).hide(context);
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
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => _getNotifications(),
          child: Column(
            children: [

              AppNavBar(title: 'Transactions', colour: app.theme == ThemeMode.light ? darkColor : Colors.white),

              Expanded(
                child: Center(
                  child: Text("You do not have notification(s) at the moment", style: GoogleFonts.manrope(

                  )),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

}
