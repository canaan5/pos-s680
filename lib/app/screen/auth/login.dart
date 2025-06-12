import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_svg/svg.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kashpay_pos/app/contract/i_user_facade.dart';
import 'package:kashpay_pos/app/di/service_locator.dart';
import 'package:kashpay_pos/app/prefs.dart';
import 'package:kashpay_pos/app/provider/app.dart';
import 'package:kashpay_pos/app/provider/loading.dart';
import 'package:kashpay_pos/app/provider/signup.dart';
import 'package:kashpay_pos/app/provider/user.dart';
import 'package:kashpay_pos/app/screen/auth/get-started.dart';
import 'package:kashpay_pos/app/utils/app-colors.dart';
import 'package:kashpay_pos/app/utils/app-dialog.dart';
import 'package:kashpay_pos/app/utils/app-nav.dart';
import 'package:kashpay_pos/app/utils/app.dart';
import 'package:kashpay_pos/app/utils/asset.dart';
import 'package:kashpay_pos/app/widget/button.dart';
import 'package:local_auth/local_auth.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:toastification/toastification.dart';
import 'package:url_launcher/url_launcher_string.dart';


class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  LoginState createState() => LoginState();
}

class LoginState extends ConsumerState<LoginScreen> {

  FlutterSecureStorage storage = const FlutterSecureStorage();
  final LocalAuthentication auth = LocalAuthentication();


  bool hidePassword = true;
  bool bioAvailable = false;
  String serial = '';

  @override
  void initState() {
    super.initState();

    Future.delayed(const Duration(milliseconds: 20), () async {

      var deviceSerial = await UserProvider.methodChannel.invokeMethod('get-serial');
      setState(() {
        serial = deviceSerial;
      });

      print('SERIAL::: $serial');
      ref.invalidate(userProvider);
    });
  }

  Future<void> signIn() async {
    final signup = ref.watch(signupProvider);

    if ( signup.password.isEmpty ) {
      AppDialog.showToast(context, ToastificationType.error, 'Your password is required');

      return;
    }

    return sendRequest();
  }


  Future<void> sendRequest() async {
    final signup = ref.watch(signupProvider);

    ref.read(loadingProvider.notifier).show(context, "Please wait...");

    // submit
    Map<String, dynamic> payload = {
      'serial': serial,
      // 'serial': '00022124733',
      'password': signup.password,
    };

    await getIt<IUserFacade>().login(payload: payload).then((response) {response
        .fold(
            (failure) {

              ref.read(loadingProvider.notifier).hide(context);

          failure.map(
              serverError: (e) {
                AppDialog.showToast(context, ToastificationType.error, title: 'SignIn Failed', e.message);
              },
              apiFailure: (e) {
                if ( e.message != null && e.message!.isNotEmpty ) {
                  AppDialog.showToast(context, ToastificationType.error, title: 'SignIn Failed', e.message!);
                }

                if ( e.data != null ) {
                  if ( e.data!.containsKey('canReset') && e.data!['canReset'] == true ) {
                    AppDialog.openBottomSheet(context, "Account Activation",
                        resizable: true, height: 10.h,
                        Column(
                          children: [

                            Gap(5.h),

                            Text('Your account is currently not active,\nwould you like to active it now?', textAlign: TextAlign.center, style: GoogleFonts.manrope(
                                fontSize: 16.sp
                            )),

                            Gap(2.h),

                            const Spacer(),

                            Align(
                              alignment: Alignment.center,
                              child: Button(
                                onPressed: () => requestOtp(),
                                text: "Yes, Activate!",
                              ),
                            ),

                            Gap(2.h),
                          ],
                        )
                    );
                  }
                }
              }
          );
        },
            (user) async {

              print('user:::: $user');

              Prefs.setBool(Prefs.firstTime, false);
              Prefs.setBool(Prefs.balanceHidden, user.hideBalance);

              // save user
              ref.read(userProvider.notifier).saveUser(user);
              ref.read(userProvider.notifier).onSerial(serial);

              Future.delayed(const Duration(seconds: 1), () => ref.read(userProvider.notifier).webToken(ref));

              await storage.write(
                key: Prefs.serial,
                value: serial,
                iOptions: AppUtil.getIOSOptions(),
                aOptions: AppUtil.getAndroidOptions(),
              );

              await storage.write(
                key: Prefs.password,
                value: signup.password,
                iOptions: AppUtil.getIOSOptions(),
                aOptions: AppUtil.getAndroidOptions(),
              );

              await storage.write(
                key: Prefs.accessToken,
                value: 'Bearer ${user.accessToken['value']}',
                iOptions: AppUtil.getIOSOptions(),
                aOptions: AppUtil.getAndroidOptions(),
              );

              await Future.delayed(const Duration(seconds: 1));

              ref.read(loadingProvider.notifier).hide(context);

              context.go('/');
            }
    );
    });
  }

  Future<void> requestOtp() async {


    ref.read(loadingProvider.notifier).show(context, "Please wait...");

    await getIt<IUserFacade>().requestOtp(phone: ref.watch(signupProvider).phone).then((response) {response
        .fold((failure) {

      ref.read(loadingProvider.notifier).hide(context);

      failure.map(
          serverError: (e) {
            AppDialog.showToast(context, ToastificationType.error, e.message);
          },
          apiFailure: (e) {
            AppDialog.showToast(context, ToastificationType.error, e.message!);
          }
      );
    }, (res) async {
      if ( res['success'] == true ) {
        context.go('/signup/verify');
      }
      else {
        AppDialog.showToast(context, ToastificationType.error, res['message']);
      }
    }
    );
    });
  }


  @override
  Widget build(BuildContext context) {

    final app = ref.read(appProvider.notifier);
    if ( app.isLight() ) {
      AppUtil.setBarColor(colorType: 'light', colorCode: primaryColour);
    }
    else {
      AppUtil.setBarColor(colorType: 'dark');
    }

    return Scaffold(
      backgroundColor: primaryColour,
      body: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [

              Gap(20.h),

              Center(child: Image.asset(Asset.logoWhite, height: 5.h)),

              Expanded(
                child: ListView(

                  children: [

                    Gap(7.h),

                    Row(
                      children: [
                        Text("Password", style: GoogleFonts.manrope(
                            color: darkColor[3], fontWeight: FontWeight.bold
                        )),

                        Expanded(
                          child: GestureDetector(
                            onTap: () => context.push('/reset-password'),
                            child: Align(
                              alignment: Alignment.centerRight,
                              child: Text('Forgot password', style: GoogleFonts.manrope(
                                  color: secondaryColour ,fontSize: 14.sp, fontWeight: FontWeight.bold
                              )),
                            ),
                          ),
                        )
                      ],
                    ),
                    const Gap(5),
                    TextFormField(
                      textInputAction: TextInputAction.next,
                      keyboardType: TextInputType.text,
                      obscureText: hidePassword,
                      decoration: InputDecoration(
                          hintText: 'Password',
                          prefixIcon: Icon(Icons.password_outlined, color: darkColor[4]),
                          suffixIcon: GestureDetector(
                              onTap: () => setState(() => hidePassword = !hidePassword),
                              child: Icon(Icons.remove_red_eye_sharp, color: darkColor[2])
                          )
                      ),
                      onChanged: (String value) => ref.read(signupProvider.notifier).onPassword(value.trim()),
                    ),

                    Gap(3.h),

                    Align(
                      alignment: Alignment.center,
                      child: Button(
                        onPressed: () => signIn(),
                        text: "Sign In",
                        colour: secondaryColour,
                      ),
                    ),

                    Container(
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
                      margin: EdgeInsets.only(bottom: 1.h),
                      child: RichText(
                        text: TextSpan(
                          text: "Don't have an account?",
                          style: GoogleFonts.manrope(color: darkColor[2], fontSize: 14.sp),
                          children: <TextSpan>[
                            TextSpan(
                                recognizer: TapGestureRecognizer()..onTap = () => AppDialog.openBottomSheet(
                                    context,
                                    height: 50,
                                    "How would you like to get Started?",
                                    ListView(
                                      children: [

                                        Gap(3.h),

                                        ListTile(
                                          contentPadding: EdgeInsets.symmetric(vertical: 2.h, horizontal: 4.w),
                                          title: Text('Link Cashbridge Account', style: GoogleFonts.manrope(
                                              fontSize: 16.sp
                                          )),
                                          trailing: SvgPicture.asset(Asset.right, width: 18, color: darkColor[4]),
                                          leading: SvgPicture.asset(Asset.userTag, width: 7.w, color: yellowColour[4]),
                                          onTap: () {
                                            context.go('/link-account');
                                          },
                                        ),

                                        Gap(2.h),

                                        ListTile(
                                          contentPadding: EdgeInsets.symmetric(vertical: 2.h, horizontal: 4.w),
                                          title: Text('Create a new Account', style: GoogleFonts.manrope(
                                              fontSize: 16.sp
                                          )),
                                          trailing: SvgPicture.asset(Asset.right, width: 18, color: darkColor[4]),
                                          leading: SvgPicture.asset(Asset.userTag, width: 7.w, color: successColour),
                                          onTap: () {
                                            context.go('/get-started');
                                          },
                                        )
                                      ],
                                    )
                                ),
                                text: ' Sign Up',
                                style: GoogleFonts.manrope(color: app.isDark() ? secondaryColour : secondaryColour, fontWeight: FontWeight.bold)
                            ),
                          ],
                        ),
                      ),
                    ),

                    Gap(2.h),
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
