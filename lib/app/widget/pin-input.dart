import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:kashpay_pos/app/prefs.dart';
import 'package:kashpay_pos/app/provider/app.dart';
import 'package:kashpay_pos/app/provider/user.dart';
import 'package:kashpay_pos/app/utils/app-colors.dart';
import 'package:kashpay_pos/app/utils/app.dart';
import 'package:kashpay_pos/app/utils/asset.dart';
import 'package:local_auth/local_auth.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:simple_shadow/simple_shadow.dart';
import 'package:vibration/vibration.dart';


class PinInput extends ConsumerStatefulWidget {
  final Function onInput;

  const PinInput({required this.onInput, Key? key}) : super(key: key);

  @override
  MyState createState() => MyState();
}

class MyState extends ConsumerState<PinInput> {

  final cFormatter = NumberFormat.simpleCurrency(name: 'NGN', decimalDigits: 0);
  String pin = '';
  int pinLength = 4;

  FlutterSecureStorage storage = const FlutterSecureStorage();
  final LocalAuthentication auth = LocalAuthentication();
  bool bioAvailable = false;

  @override
  void initState() {
    super.initState();

    Future.delayed(const Duration(milliseconds: 1), () async {
      bool ba = await auth.canCheckBiometrics && await auth.isDeviceSupported();
      setState(() {
        bioAvailable = ba;
      });
    });

    Future.delayed(const Duration(milliseconds: 200), () async {

      if ( !bioAvailable ) return;

      bool didAuthenticate = await auth.authenticate(localizedReason: 'Please select biometric authentication method');

      if ( !didAuthenticate ) {
        return;
      }

      String? myPin = await storage.read(
        key: Prefs.pin,
        iOptions: AppUtil.getIOSOptions(),
        aOptions: AppUtil.getAndroidOptions(),
      );

      myPin ??= '0000';

      context.pop();
      return widget.onInput(myPin);
    });
  }

  @override
  Widget build(BuildContext context) {

    final app = ref.watch(appProvider.notifier);

    return SafeArea(
      child: Container(
        height: 70.h,
        color: Colors.transparent,
        padding: const EdgeInsets.symmetric(horizontal: 15),
        child: Column(
          children: [

            // Gap(2.h),
            //
            // Text("Authorization", textAlign: TextAlign.center, style: GoogleFonts.manrope(
            //   color: darkColor, fontSize: 20.sp, fontWeight: FontWeight.w600
            // )),

            Gap(.5.h),

            Text("Kindly authorize this action using your \nPIN ", textAlign: TextAlign.center, style: GoogleFonts.manrope(
                color: darkColor[3], fontSize: 16.sp,
            )),

            Gap(2.h),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: inputFields(),
            ),


            // const Spacer(),

            Expanded(
              child: Column(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        for(var i in ['1', '2', '3'])
                          getInputWidget(i),
                      ],
                    ),
                  ),

                  Expanded(
                    child: Row(
                      children: [
                        for(var i in ['4', '5', '6'])
                          getInputWidget(i),
                      ],
                    ),
                  ),

                  Expanded(
                    child: Row(
                      children: [
                        for(var i in ['7', '8', '9'])
                          getInputWidget(i),
                      ],
                    ),
                  ),


                  Expanded(
                    child: Row(
                      children: [
                        // Expanded(
                        //   child: GestureDetector(
                        //     onTap: () async {
                        //
                        //       if ( !bioAvailable ) return;
                        //
                        //       bool didAuthenticate = await auth.authenticate(localizedReason: 'Please select biometric authentication method');
                        //
                        //       if ( !didAuthenticate ) {
                        //         return;
                        //       }
                        //
                        //       String? myPin = await storage.read(
                        //         key: Prefs.pin,
                        //         iOptions: AppUtil.getIOSOptions(),
                        //         aOptions: AppUtil.getAndroidOptions(),
                        //       );
                        //
                        //       if ( myPin == null ) {
                        //         ref.watch(userProvider.notifier).logout();
                        //         context.pop();
                        //
                        //         context.go('/pin-setup');
                        //         return;
                        //       }
                        //
                        //       context.pop();
                        //       return widget.onInput(myPin);
                        //     },
                        //     child: Center(
                        //       child: SvgPicture.asset(Asset.biometric, color: app.isDark() ? blueColour : primaryColour, width: 9.w),
                        //     ),
                        //   ),
                        // ),

                        getInputWidget(''),

                        getInputWidget('0'),

                        getDeleteIcon(),
                      ],
                    ),
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> inputFields() {
    final app = ref.watch(appProvider.notifier);
    List<Widget> inputs = [];

    for (int i = 0; i < pinLength; i++) {
      inputs.add(Container(
        margin: const EdgeInsets.only(right: 16),
        height: 13.w,
        width: 13.w,
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: i >= pin.length ? secondaryColour : app.isDark() ? bgColour : primaryColour )
          )
        ),
        child: Center(
          child: i >= pin.length ? const SizedBox.shrink()
              : Container(
                  width: 10, height: 10,
                  decoration: BoxDecoration(
                    color: app.isDark() ? bgColour : primaryColour,
                    borderRadius: BorderRadius.circular(8),
                  )
              ),
        ),
      ));
    }

    return inputs;
  }

  Widget getInputWidget( String value ) {
    final app = ref.watch(appProvider.notifier);
    return Expanded(
        child: InkWell(
          onTap: () => input(value),
          child: Container(
            alignment: Alignment.center,
            child: SimpleShadow(
              opacity: 0.2,
              color: darkColor,
              offset: const Offset(4, 5),
              sigma: 2,
              child: Text(value, style: GoogleFonts.manrope(
                fontSize: 20.sp, color: app.isDark() ? bgColour : darkColor, fontWeight: FontWeight.w600
              )),
            )
          ),
        )
    );
  }

  Widget getDeleteIcon() {
    final app = ref.watch(appProvider.notifier);
    return Expanded(
        child: InkWell(
          onTap: () => deleteLastInput(),
          child: Container(
              alignment: Alignment.center,
              child: Icon(Icons.backspace_sharp, color: app.isDark() ? errorColour : secondaryColour)
          ),
        )
    );
  }

  void input( String value ) async {
    Vibration.vibrate(duration: 50);

    if ( value.isEmpty ) return;
    if ( pin.length >= pinLength ) return;

    setState(() {
      pin = '$pin$value';
    });

    await Future.delayed(const Duration(milliseconds: 20));

    if ( pin.length == pinLength ) {
      await storage.write(
        key: Prefs.pin,
        value: pin,
        iOptions: AppUtil.getIOSOptions(),
        aOptions: AppUtil.getAndroidOptions(),
      );

      context.pop();

      widget.onInput(pin);
    }
  }

  void deleteLastInput() {
    var newPin = pin;

    if ( newPin.isEmpty) {
      context.pop();
      return;
    }

    newPin = pin.substring(0, pin.length - 1);
    Vibration.vibrate(duration: 50);

    setState(() {
      pin = newPin;
    });
  }
}
