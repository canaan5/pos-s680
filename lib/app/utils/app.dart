import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/src/consumer.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kashpay_pos/app/provider/app.dart';
import 'package:kashpay_pos/app/utils/app-colors.dart';
import 'package:kashpay_pos/app/utils/asset.dart';
import 'package:responsive_sizer/responsive_sizer.dart';


class AppUtil {
  static Key key = UniqueKey();
  static GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  static const kAnimationDuration = Duration(milliseconds: 500);

  static OutlineInputBorder inputBorderStyle = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: bgColour2, width: .6)
  );

  static OutlineInputBorder inputBorderStyleDark = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: darkColor[7] as Color, width: 1)
  );

  static OutlineInputBorder focusBorderStyle = OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide(color: darkColor[6] as Color, width: 1)
  );

  static OutlineInputBorder focusBorderStyleDark = OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: const BorderSide(color: bgColour2, width: 1)
  );

  static OutlineInputBorder errorBorder = OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: const BorderSide(color: errorColour, width: 1)
  );

  static ThemeData lightTheme(context) {
    final textTheme = Theme.of(context).textTheme;
    return ThemeData(
      primaryColor: primaryColour,
      textTheme: GoogleFonts.manropeTextTheme(textTheme).copyWith(
        bodySmall: GoogleFonts.manrope(textStyle: textTheme.bodySmall, height: 1.5, letterSpacing: .2),
        bodyMedium: GoogleFonts.manrope(textStyle: textTheme.bodyMedium, height: 1.7, letterSpacing: .2),
        bodyLarge: GoogleFonts.manrope(textStyle: textTheme.bodyLarge, height: 1.9, letterSpacing: .2),
      ),
      scaffoldBackgroundColor: Colors.white,
      appBarTheme: AppBarTheme(
        elevation: 0,
        toolbarTextStyle: GoogleFonts.manrope(
          color: darkColor,
          fontSize: 22.sp,
          fontWeight: FontWeight.w800,
        ),
        titleTextStyle: GoogleFonts.manrope(
          color: darkColor,
          fontSize: 22.sp,
          fontWeight: FontWeight.w800,
        ),
      ),
      colorScheme: ColorScheme.light(secondary: darkColor[5] as Color, primary: primaryColour, background: Colors.white, surfaceTint: Colors.white),
      unselectedWidgetColor: primaryColour,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: CupertinoPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        }
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
        border: inputBorderStyle,
        focusedBorder: focusBorderStyle,
        enabledBorder: inputBorderStyle,
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: darkColor[2] as Color, width: 1)
        ),
        hintStyle: GoogleFonts.manrope(color: darkColor[2], fontSize: 16.sp),
        errorStyle: const TextStyle(color: errorColour),
        errorBorder: errorBorder
      ),
      cardTheme: const CardThemeData(
        color: Colors.white,
        elevation: .2,
      )
    );

  }

  static ThemeData darkTheme(context) {
    final textTheme = Theme.of(context).textTheme;
    return ThemeData(
      primaryColor: primaryColour,
      textTheme: GoogleFonts.manropeTextTheme(textTheme).copyWith(
        bodySmall: GoogleFonts.manrope(textStyle: textTheme.bodySmall, height: 1.5, letterSpacing: .2, color: bgColour),
        bodyMedium: GoogleFonts.manrope(textStyle: textTheme.bodyMedium, height: 1.7, letterSpacing: .2, color: bgColour),
        bodyLarge: GoogleFonts.manrope(textStyle: textTheme.bodyLarge, height: 1.9, letterSpacing: .2, color: bgColour),
      ),
      scaffoldBackgroundColor: darkColor,
      appBarTheme: AppBarTheme(
        elevation: 0,
        toolbarTextStyle: GoogleFonts.manrope(
          color: bgColour,
          fontSize: 22.sp,
          fontWeight: FontWeight.w800,
        ),
        titleTextStyle: GoogleFonts.manrope(
          color: bgColour,
          fontSize: 22.sp,
          fontWeight: FontWeight.w800,
        ),
      ),
      colorScheme: const ColorScheme.dark(secondary: primaryColour, primary: secondaryColour, background: primaryColour, surfaceTint: primaryColour),
      unselectedWidgetColor: primaryColour,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: CupertinoPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        }
      ),
      inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: darkColor,
          contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
          border: inputBorderStyleDark,
          focusedBorder: focusBorderStyleDark,
          enabledBorder: inputBorderStyleDark,
          disabledBorder: inputBorderStyleDark,
          hintStyle: GoogleFonts.manrope(color: darkColor[6], fontSize: 16.sp),
          errorStyle: const TextStyle(color: errorColour),
          errorBorder: errorBorder
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: darkColor[9],
      ),

      cardTheme: CardThemeData(
        color: darkColor[9],
        elevation: .2,
      )
    );

  }


  static Future<void> setBarColor({
    String type = 'all',
    String colorType = 'light',
    Color? colorCode,
    Color? bottomColor
  }) async {

    Color backColour = bgColour;
    // Color contentColour = darkColor;
    Brightness brightness = Brightness.light;

    if ( colorType == 'dark' ) {
      backColour = darkColor;
      brightness = Brightness.light;
    }
    else if ( colorType == 'primary' ) {
      backColour = primaryColour;
      brightness = Brightness.light;
    }
    else {
      backColour = bgColour;
      brightness = Brightness.dark;
    }

    if ( colorCode != null ) {
      backColour = colorCode;
    }

    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
        statusBarColor: backColour,
        statusBarBrightness: brightness,
        statusBarIconBrightness: brightness,
        systemNavigationBarColor: bottomColor ?? backColour,
        systemNavigationBarIconBrightness: brightness
    ));
  }

  static AnimatedContainer slideIndicator({int? index, int? currentPage}) {
    return AnimatedContainer(
      duration: AppUtil.kAnimationDuration,
      margin: const EdgeInsets.only(right: 5),
      height: 5,
      width: currentPage == index ? 24 : 5,
      decoration: BoxDecoration(
        color: currentPage == index
            ? primaryColour
            : darkColor[1],
        borderRadius: BorderRadius.circular(20),
      ),
    );
  }


  static Map serviceIcons(WidgetRef ref) {

    ThemeMode them = ref.watch(appProvider).theme;

    EdgeInsets padding = EdgeInsets.all(2.5.w);
    Color colour = them == ThemeMode.light ? Colors.white : primaryColour[11] as Color;
    BoxDecoration decoration = BoxDecoration(
        color: colour,
        borderRadius: BorderRadius.circular(15)
    );

    return {
      'fundinginbound': Container(
        padding: padding,
        decoration: decoration,
        child: SvgPicture.asset(Asset.add, color: Colors.purple, width: 6.w),
      ),
      'banktransfer': Container(
        padding: padding,
        decoration: decoration,
        child: SvgPicture.asset(Asset.send, color: successColour, width: 6.w),
      ),
      'airtime': Container(
        padding: padding,
        decoration: decoration,
        child: SvgPicture.asset(Asset.call, color: tertiaryColour, width: 6.w),
      ),
      'internetdata': Container(
        padding: padding,
        decoration: decoration,
        child: SvgPicture.asset(Asset.internet, color: primaryColour, width: 6.w),
      ),
      'electricity': Container(
        padding: padding,
        decoration: decoration,
        child: SvgPicture.asset(Asset.bulb, color: secondaryColour, width: 6.w),
      ),
      'cabletv': Container(
        padding: padding,
        decoration: decoration,
        child: SvgPicture.asset(Asset.tv, color: errorColour, width: 6.w),
      ),
      'betting': Container(
        padding: padding,
        decoration: decoration,
        child: SvgPicture.asset(Asset.bet, color: Colors.purple, width: 6.w),
      ),
      'cashoutwithdrawal': Container(
        padding: padding,
        decoration: decoration,
        child: SvgPicture.asset(Asset.cashout, color: blueColour, width: 6.w),
      ),
    };
  }

  static Map serviceIcons2(WidgetRef ref) {

    ThemeMode theme = ref.watch(appProvider).theme;

    return {
      'fundinginbound': SvgPicture.asset(Asset.add, color: theme == ThemeMode.dark ? darkColor[1] : bgColour, width: 6.w),
      'banktransfer': SvgPicture.asset(Asset.send, color: theme == ThemeMode.dark ? darkColor[1] : bgColour, width: 6.w),
      'airtime': SvgPicture.asset(Asset.call, color: theme == ThemeMode.dark ? darkColor[1] : bgColour, width: 6.w),
      'internetdata': SvgPicture.asset(Asset.internet, color: theme == ThemeMode.dark ? darkColor[1] : bgColour, width: 6.w),
      'electricity': SvgPicture.asset(Asset.bulb, color: theme == ThemeMode.dark ? darkColor[1] : bgColour, width: 6.w),
      'cabletv': SvgPicture.asset(Asset.internet, color: theme == ThemeMode.dark ? darkColor[1] : bgColour, width: 6.w),
      'betting': SvgPicture.asset(Asset.bet, color: theme == ThemeMode.dark ? darkColor[1] : bgColour, width: 6.w),
      'cashoutwithdrawal': SvgPicture.asset(Asset.cashout, color: blueColour, width: 6.w),
    };
  }

  static Map serviceIconColour(WidgetRef ref) {
    return {
      'fundinginbound': primaryColour,
      'banktransfer': successColour,
      'airtime': tertiaryColour,
      'internetdata': primaryColour,
      'electricity': secondaryColour,
      'cabletv': errorColour,
      'betting': Colors.purple,
    };
  }

  static Map providerImages() {
    return {
      'mtn': SvgPicture.asset(Asset.call, width: 8.w, color: secondaryColour),
    };
  }


  static Future<String?> deviceId() async {
    var deviceInfo = DeviceInfoPlugin();

    if (Platform.isIOS) { // import 'dart:io'
      var iosDeviceInfo = await deviceInfo.iosInfo;
      return iosDeviceInfo.identifierForVendor; // unique ID on iOS
    } else if(Platform.isAndroid) {
      var androidDeviceInfo = await deviceInfo.androidInfo;
      return androidDeviceInfo.id; // unique ID on Android
    }

    return null;
  }

  static void log( String data ) {
    if ( kDebugMode ) {
      print(data);
    }
  }


  static IOSOptions getIOSOptions() => const IOSOptions();

  static AndroidOptions getAndroidOptions() => const AndroidOptions(encryptedSharedPreferences: true);
}
