import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kashpay_pos/app/contract/i_user_facade.dart';
import 'package:kashpay_pos/app/di/service_locator.dart';
import 'package:kashpay_pos/app/prefs.dart';
import 'package:kashpay_pos/app/provider/app.dart';
import 'package:kashpay_pos/app/provider/loading.dart';
import 'package:kashpay_pos/app/provider/user.dart';
import 'package:kashpay_pos/app/utils/app-colors.dart';
import 'package:kashpay_pos/app/utils/app-dialog.dart';
import 'package:kashpay_pos/app/utils/app.dart';
import 'package:kashpay_pos/app/utils/asset.dart';
import 'package:kashpay_pos/app/widget/button.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:toastification/toastification.dart';

// The login gate: shown on every boot once the device is activated and
// onboarded. The hardware already re-authenticated silently (device secret);
// this verifies the operator's login password before the dashboard opens.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  LoginState createState() => LoginState();
}

class LoginState extends ConsumerState<LoginScreen> {
  String password = '';
  bool obscure = true;

  Future<void> submit() async {
    if (password.trim().isEmpty) {
      AppDialog.showToast(context, ToastificationType.error, 'Enter your password');
      return;
    }

    ref.read(loadingProvider.notifier).show(context, 'Logging in...');

    await getIt<IUserFacade>().login(payload: {'password': password.trim()}).then((response) {
      response.fold((failure) {
        ref.read(loadingProvider.notifier).hide(context);
        failure.map(
          serverError: (e) => AppDialog.showToast(context, ToastificationType.error, title: 'Login failed', e.message),
          apiFailure: (e) {
            // Onboarding not finished (no password on record yet) → set it up.
            final msg = (e.message ?? '').toLowerCase();
            if (msg.contains('complete device setup') || msg.contains('no login password')) {
              if (mounted) context.go('/set-password');
              return;
            }
            AppDialog.showToast(context, ToastificationType.error, title: 'Login failed', e.message ?? 'Incorrect password');
          },
        );
      }, (_) {
        // Stamp the operator session so subsequent boots skip the login gate
        // until ENV.operatorSessionTtl lapses (or the operator logs out).
        Prefs.setInt(Prefs.loginAt, DateTime.now().millisecondsSinceEpoch);
        ref.read(loadingProvider.notifier).hide(context);
        if (mounted) context.go('/');
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final app = ref.read(appProvider.notifier);
    AppUtil.setBarColor(colorType: app.isLight() ? 'light' : 'dark', colorCode: app.isLight() ? primaryColour : null);

    final business = ref.watch(userProvider).businessName;

    return Scaffold(
      backgroundColor: primaryColour,
      body: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Gap(10.h),
              Center(child: Image.asset(Asset.logoWhite, height: 5.h)),
              Expanded(
                child: ListView(
                  children: [
                    Gap(6.h),
                    Text('Welcome back', style: GoogleFonts.manrope(
                      color: Colors.white, fontSize: 18.sp, fontWeight: FontWeight.bold,
                    )),
                    const Gap(8),
                    Text(
                      business.isNotEmpty ? 'Log in to $business to continue.' : 'Enter your password to continue.',
                      style: GoogleFonts.manrope(color: darkColor[3], fontSize: 13.sp),
                    ),
                    Gap(4.h),
                    Text('Password', style: GoogleFonts.manrope(
                      color: darkColor[3], fontWeight: FontWeight.bold,
                    )),
                    const Gap(5),
                    TextFormField(
                      obscureText: obscure,
                      keyboardType: TextInputType.visiblePassword,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: 'Enter your password',
                        prefixIcon: Icon(Icons.lock_outline, color: darkColor[4]),
                        suffixIcon: IconButton(
                          icon: Icon(obscure ? Icons.visibility_off : Icons.visibility, color: darkColor[4]),
                          onPressed: () => setState(() => obscure = !obscure),
                        ),
                      ),
                      onChanged: (v) => password = v,
                      onFieldSubmitted: (_) => submit(),
                    ),
                    Gap(4.h),
                    Align(
                      child: Button(onPressed: submit, text: 'Log in', colour: secondaryColour),
                    ),
                    Gap(2.h),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
