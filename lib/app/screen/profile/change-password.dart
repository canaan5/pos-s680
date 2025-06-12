import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kashpay_pos/app/contract/i_user_facade.dart';
import 'package:kashpay_pos/app/di/service_locator.dart';
import 'package:kashpay_pos/app/prefs.dart';
import 'package:kashpay_pos/app/provider/loading.dart';
import 'package:kashpay_pos/app/utils/app-colors.dart';
import 'package:kashpay_pos/app/utils/app-dialog.dart';
import 'package:kashpay_pos/app/utils/app.dart';
import 'package:kashpay_pos/app/utils/asset.dart';
import 'package:kashpay_pos/app/widget/button.dart';
import 'package:kashpay_pos/app/widget/pin-input.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:toastification/toastification.dart';



class ChangePasswordScreen extends ConsumerStatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  ChangePasswordState createState() => ChangePasswordState();
}

class ChangePasswordState extends ConsumerState<ChangePasswordScreen> {

  TextEditingController passCtrl = TextEditingController();
  TextEditingController newPassCtrl = TextEditingController();
  TextEditingController cNewPassCtrl = TextEditingController();

  bool bioAvailable = false;
  bool hidePassword = true;

  Future<void> submit() async {
    String password = passCtrl.text;
    String newPassword = newPassCtrl.text;
    String cNewPassword = cNewPassCtrl.text;


    if ( password.isEmpty ) {
      AppDialog.showToast(context, ToastificationType.error, 'Password is required');

      return;
    }

    if ( newPassword.isEmpty ) {
      AppDialog.showToast(context, ToastificationType.error, 'New Password is required');

      return;
    }

    if ( cNewPassword.isEmpty ) {
      AppDialog.showToast(context, ToastificationType.error, 'Password Confirmation is required');

      return;
    }

    if ( newPassword != cNewPassword ) {
      AppDialog.showToast(context, ToastificationType.error, 'Mismatched Password');

      return;
    }

    AppDialog.openBottomSheet(context, "Authorization", PinInput(onInput: (pin) => sendRequest(pin)));
  }


  Future<void> sendRequest(String pin) async {

    String password = passCtrl.text;
    String newPassword = newPassCtrl.text;
    String cNewPassword = cNewPassCtrl.text;

    ref.read(loadingProvider.notifier).show(context, 'Updating Password, Please wait...');

    await getIt<IUserFacade>().changePassword(payload: {
      "password": password,
      "newPassword": newPassword,
      "confirmPassword": cNewPassword,
    }).then((response) {response
        .fold(
            (failure) {

          ref.read(loadingProvider.notifier).hide(context);

          failure.map(
              serverError: (e) {
                AppDialog.showToast(context, ToastificationType.error, e.message);
              },
              apiFailure: (e) {
                AppDialog.showToast(context, ToastificationType.error, e.message!);
              }
          );
        }, (data) async {
              ref.read(loadingProvider.notifier).hide(context);

              context.pop();

              AppDialog.showToast(context, ToastificationType.error, data['message']);

              FlutterSecureStorage storage = const FlutterSecureStorage();
              await storage.write(
                key: Prefs.password,
                value: newPassword,
                iOptions: AppUtil.getIOSOptions(),
                aOptions: AppUtil.getAndroidOptions(),
              );
            });
    });
  }


  @override
  Widget build(BuildContext context) {

    AppUtil.setBarColor(colorCode: bgColour);

    return Scaffold(
      backgroundColor: bgColour,
      body: SafeArea(
        child: Container(
          width: 100.w,
          height: 100.h,
          padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              Gap(2.h),

              Row(
                children: [
                  Expanded(
                      child: Text('Change Password', style: GoogleFonts.manrope(
                          color: darkColor, fontWeight: FontWeight.bold, fontSize: 20.sp
                      ))
                  ),

                  GestureDetector(
                      onTap: () => context.pop(),
                      child: SvgPicture.asset(Asset.closeLight, color: secondaryColour)
                  )
                ],
              ),

              Gap(3.h),

              Expanded(
                  child: ListView(
                    children: [
                      Gap(5.h),

                      TextFormField(
                        controller: passCtrl,
                        textInputAction: TextInputAction.next,
                        keyboardType: TextInputType.text,
                        style: const TextStyle(color: darkColor),
                        obscureText: hidePassword,
                        decoration: InputDecoration(
                          label: const Text('Current Password'),
                          suffixIcon: GestureDetector(
                              onTap: () => setState(() => hidePassword = !hidePassword),
                              child: SvgPicture.asset(hidePassword ? Asset.lock : Asset.lockSlash, fit: BoxFit.scaleDown, color: darkColor[3])
                          )
                        ),
                      ),

                      Gap(3.h),

                      TextFormField(
                        controller: newPassCtrl,
                        textInputAction: TextInputAction.next,
                        keyboardType: TextInputType.text,
                        style: const TextStyle(color: darkColor),
                        obscureText: hidePassword,
                        decoration: const InputDecoration(
                            label: Text('New Password')
                        ),
                      ),

                      Gap(3.h),

                      TextFormField(
                        controller: cNewPassCtrl,
                        textInputAction: TextInputAction.next,
                        keyboardType: TextInputType.text,
                        style: const TextStyle(color: darkColor),
                        obscureText: hidePassword,
                        decoration: const InputDecoration(
                            label: Text('Confirm New Password')
                        ),
                      ),



                      Gap(5.h),

                      Align(
                        alignment: Alignment.center,
                        child: Button(
                          onPressed: () => submit(),
                          text: "Change Password",
                          colour: primaryColour,
                            // darkColor: darkColor
                        ),
                      ),
                    ],
                  )
              ),
            ],
          ),
        ),
      ),
    );
  }

}
