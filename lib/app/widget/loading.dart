import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kashpay_pos/app/provider/app.dart';
import 'package:kashpay_pos/app/provider/loading.dart';
import 'package:kashpay_pos/app/utils/app-colors.dart';
import 'package:responsive_sizer/responsive_sizer.dart';


class Loading extends ConsumerStatefulWidget {
  // final Widget child;

  const Loading({Key? key}) : super(key: key);
  // const Loading({Key? key, required this.child}) : super(key: key);

  @override
  LoadingState createState() => LoadingState();
}

class LoadingState extends ConsumerState<Loading> with SingleTickerProviderStateMixin {

  bool visible = true;
  Timer? timer;

  @override
  initState() {
    super.initState();

    timer = Timer.periodic(const Duration(milliseconds: 600), (timer) {
      setState(() {
        visible = !visible;
      });
    });
  }

  @override
  dispose() {
    timer!.cancel();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    final app = ref.watch(appProvider.notifier);
    final loading = ref.watch(loadingProvider);

    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
      child: Container(
        height: 30.h,
        width: 100.w,
        decoration: BoxDecoration(
          color: app.isDark() ? darkColor[9] : Colors.white,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(24)
          )
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            SpinKitSpinningLines(
              color: primaryColour[5] as Color,
              size: 50.0,
            ),

            if (loading.message.isNotEmpty)
              Container(
                width: MediaQuery.of(context).size.width,
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 20),
                child: Text(loading.message, textAlign: TextAlign.center, style: GoogleFonts.manrope(
                    color: app.isDark() ? bgColour : darkColor, letterSpacing: 1
                )),
              ),
          ],
        ),
      ),
    );
  }
}
