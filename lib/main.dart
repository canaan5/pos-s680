import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:injectable/injectable.dart';
import 'package:kashpay_pos/app/db/object_box.dart';
import 'package:kashpay_pos/app/di/service_locator.dart';
import 'package:kashpay_pos/app/env.dart';
import 'package:kashpay_pos/app/prefs.dart';
import 'package:kashpay_pos/app/provider/app.dart';
import 'package:kashpay_pos/app/router.dart';
import 'package:kashpay_pos/app/service/update_service.dart';
import 'package:kashpay_pos/app/utils/app.dart';
import 'package:kashpay_pos/app/utils/back-button.dart';
import 'package:kashpay_pos/app/utils/logging.dart';
import 'package:responsive_sizer/responsive_sizer.dart';


late ObjectBox objectBox;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Manrope/Inter/PublicSans are pre-bundled under assets/google_fonts/. Forbid
  // the runtime HTTP fetch from fonts.gstatic.com: on the POS terminal it
  // stalled and janked every screen's first paint (slow CPU + flaky network)
  // and silently failed offline. With fetching off, google_fonts loads the
  // bundled asset weights only.
  GoogleFonts.config.allowRuntimeFetching = false;

  configureInjection(ENV.appDebug ? Environment.dev : Environment.prod);
  CustomLogs.setupLogging();

  objectBox = await ObjectBox.create();

  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]).then((_) {
    runApp(
        const ProviderScope(
          child: MyApp(),
        )
    );
  });
}


class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key});

  @override
  MyAppState createState() => MyAppState();
}

class MyAppState extends ConsumerState<MyApp> {

  @override
  initState() {

    Future.delayed(const Duration(milliseconds: 10), () async {
      String? deviceId = await AppUtil.deviceId();
      Prefs.setString(Prefs.deviceId, deviceId!);

      // Reads + persists the installed version + build number so the HTTP
      // interceptor can stamp the X-App-Version-Code header (drives the
      // server-side 426 version gate) without an async call per request.
      await UpdateService.init();
    });

    super.initState();

    Future.delayed(const Duration(seconds: 1), () {
      ref.read(appProvider.notifier).setTheme(Prefs.getString(Prefs.theme) ?? 'LIGHT');
    });
  }

  @override
  Widget build(BuildContext context) {

    return ResponsiveSizer(
        builder: (context, orientation, deviceType) {
          // ScreenUtil is initialized here (design size matches the business
          // app, 393x852) so the ported VAS/transfer/history screens scale via
          // .sp/.w/.h exactly as designed. Coexists with ResponsiveSizer, which
          // the existing POS screens use.
          return ScreenUtilInit(
            designSize: const Size(393, 852),
            minTextAdapt: true,
            builder: (context, child) => GestureDetector(
            onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
            child: MaterialApp.router(

                debugShowCheckedModeBanner: false,
                // themeMode: ref.watch(appProvider).theme,
                themeMode: ref.watch(appProvider).theme == ThemeMode.light ? ThemeMode.light : ThemeMode.dark,
                title: ENV.appName,
                theme: AppUtil.lightTheme(context),
                darkTheme: AppUtil.darkTheme(context),
                // Expanded from routerConfig so we can supply a custom
                // backButtonDispatcher (the two are mutually exclusive). The
                // dispatcher intercepts the Android hardware back button so it
                // can never silently exit the app; an exit-confirmation modal
                // is shown once there is no in-app route left to pop.
                routerDelegate: router.routerDelegate,
                routeInformationParser: router.routeInformationParser,
                routeInformationProvider: router.routeInformationProvider,
                backButtonDispatcher: ConfirmExitBackButtonDispatcher()
            ),
          ),
          );
        }
    );
  }
}
