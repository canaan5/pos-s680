import 'package:animated_bottom_navigation_bar/animated_bottom_navigation_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kashpay_pos/app/provider/app.dart';
import 'package:kashpay_pos/app/screen/activity.dart';
import 'package:kashpay_pos/app/screen/history.dart';
import 'package:kashpay_pos/app/screen/home.dart';
import 'package:kashpay_pos/app/screen/profile/profile.dart';
import 'package:kashpay_pos/app/utils/app-colors.dart';
import 'package:kashpay_pos/app/utils/app.dart';
import 'package:kashpay_pos/app/utils/asset.dart';
import 'package:responsive_sizer/responsive_sizer.dart';


class AppNavScreen extends ConsumerStatefulWidget {
  const AppNavScreen({this.screen, Key? key}) : super(key: key);

  final int? screen;

  @override
  AppNavState createState() => AppNavState();
}

class AppNavState extends ConsumerState<AppNavScreen> {

  int currentPage = 0;

  PageController pageCtrl = PageController(
      initialPage: 0,
      keepPage: true,
      viewportFraction: 1
  );

  List<Map<String, dynamic>> menuItems = [
    {'title': 'Home', 'icon': Asset.home},
    {'title': 'Activity', 'icon': Asset.activity},
    {'title': 'History', 'icon': Asset.history},
    {'title': 'Profile', 'icon': Asset.profile},
  ];

  List<Widget> screens = [
    const KeepAlivePage(keepAlive: false, child: HomeScreen()),
    const KeepAlivePage(keepAlive: false, child: ActivityScreen()),
    const KeepAlivePage(keepAlive: false, child: HistoryScreen()),
    const KeepAlivePage(keepAlive: false, child: ProfileScreen()),
  ];

  @override
  void initState() {
    super.initState();

    if ( widget.screen != null ) {
      Future.delayed(const Duration(milliseconds: 10), () => pageCtrl.jumpToPage(widget.screen!));
    }
  }


  @override
  Widget build(BuildContext context) {

    final app = ref.watch(appProvider);

    if ( app.theme == ThemeMode.light) {
      AppUtil.setBarColor(colorCode: Colors.white, type: 'bottom', bottomColor: Colors.white);
    }
    else {
      AppUtil.setBarColor(colorCode: darkColor, type: 'bottom');
    }

    return Scaffold(
      body: PageView.builder(
          physics: const NeverScrollableScrollPhysics(),
          controller: pageCtrl,
          scrollDirection: Axis.horizontal,
          padEnds: false,
          itemCount: screens.length,
          onPageChanged: (index) {
            setState(() {
              currentPage = index;
            });
          },
          itemBuilder: (context, index) {
            return screens[index];
          }
      ),
      // floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      // floatingActionButton: FloatingActionButton(
      //   onPressed: () {  },
      //   shape: RoundedRectangleBorder(
      //       borderRadius: BorderRadius.circular(100.w)
      //   ),
      //   child: SvgPicture.asset(Asset.scan, color: Colors.white),
      // ),
      bottomNavigationBar: AnimatedBottomNavigationBar.builder(
        itemCount: menuItems.length,
        tabBuilder: (int index, bool isActive) {
          final item = menuItems[index];
          final color = isActive ? (app.theme == ThemeMode.light ? primaryColour : secondaryColour) : darkColor[4];
          final weight = isActive ? FontWeight.w900 : FontWeight.normal;

          return Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [

              SvgPicture.asset(item['icon'], color: isActive ? ((app.theme == ThemeMode.light ? primaryColour : secondaryColour)) : darkColor[3]),

               const SizedBox(height: 5),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  item['title'],
                  maxLines: 1,
                  style: GoogleFonts.manrope(color: color, fontWeight: weight, fontSize: 14.sp),
                ),
              ),

              const SizedBox(height: 3),
            ],
          );
        },
        backgroundColor: app.theme == ThemeMode.light ? Colors.white : darkColor,
        activeIndex: currentPage,
        splashColor: app.theme == ThemeMode.light ? Colors.white : darkColor,
        gapLocation: GapLocation.none ,
        onTap: (index) {
          pageCtrl.jumpToPage(index);
        },
        height: 8.5.h,
        elevation: 20,
      ),
    );
  }
}

class KeepAlivePage extends StatefulWidget {
  const KeepAlivePage({Key? key, required this.child, this.keepAlive = true}) : super(key: key);

  final Widget child;
  final bool keepAlive;

  @override
  KeepAlivePageState createState() => KeepAlivePageState();
}

class KeepAlivePageState extends State<KeepAlivePage> with AutomaticKeepAliveClientMixin {

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return widget.child;
  }

  @override
  bool get wantKeepAlive => widget.keepAlive;
}
