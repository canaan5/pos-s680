import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kashpay_pos/app/contract/i_user_facade.dart';
import 'package:kashpay_pos/app/di/service_locator.dart';
import 'package:kashpay_pos/app/provider/app.dart';
import 'package:kashpay_pos/app/provider/loading.dart';
import 'package:kashpay_pos/app/utils/app-colors.dart';
import 'package:kashpay_pos/app/utils/app-dialog.dart';
import 'package:kashpay_pos/app/utils/app.dart';
import 'package:kashpay_pos/app/utils/asset.dart';
import 'package:kashpay_pos/app/widget/button.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:toastification/toastification.dart';

// Step 1 of post-activation onboarding: the operator sets the POS login
// password (registered with the backend). Next → Set transaction PIN.
class SetPasswordScreen extends ConsumerStatefulWidget {
  const SetPasswordScreen({super.key});

  @override
  SetPasswordState createState() => SetPasswordState();
}

class SetPasswordState extends ConsumerState<SetPasswordScreen> {
  String password = '';
  String confirm = '';
  bool obscure = true;

  Future<void> submit() async {
    if (password.length < 6) {
      AppDialog.showToast(context, ToastificationType.error, 'Password must be at least 6 characters');
      return;
    }
    if (password != confirm) {
      AppDialog.showToast(context, ToastificationType.error, 'Passwords do not match');
      return;
    }

    ref.read(loadingProvider.notifier).show(context, 'Setting password...');

    await getIt<IUserFacade>().setPassword(payload: {'password': password}).then((response) {
      response.fold((failure) {
        ref.read(loadingProvider.notifier).hide(context);
        failure.map(
          serverError: (e) => AppDialog.showToast(context, ToastificationType.error, title: 'Could not set password', e.message),
          apiFailure: (e) => AppDialog.showToast(context, ToastificationType.error, title: 'Could not set password', e.message ?? 'Please try again'),
        );
      }, (_) {
        ref.read(loadingProvider.notifier).hide(context);
        if (mounted) context.go('/set-pin');
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final app = ref.read(appProvider.notifier);
    AppUtil.setBarColor(colorType: app.isLight() ? 'light' : 'dark', colorCode: app.isLight() ? primaryColour : null);

    return Scaffold(
      backgroundColor: primaryColour,
      body: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Gap(8.h),
              Center(child: Image.asset(Asset.logoWhite, height: 5.h)),
              Expanded(
                child: ListView(
                  children: [
                    Gap(5.h),
                    Text('Set your login password', style: GoogleFonts.manrope(
                      color: Colors.white, fontSize: 18.sp, fontWeight: FontWeight.bold,
                    )),
                    const Gap(8),
                    Text('You’ll enter this each time you open this POS.', style: GoogleFonts.manrope(
                      color: darkColor[3], fontSize: 13.sp,
                    )),
                    Gap(3.h),
                    _label('Password'),
                    const Gap(5),
                    _field(
                      hint: 'Create a password',
                      obscure: obscure,
                      onChanged: (v) => password = v,
                      trailing: IconButton(
                        icon: Icon(obscure ? Icons.visibility_off : Icons.visibility, color: darkColor[4]),
                        onPressed: () => setState(() => obscure = !obscure),
                      ),
                    ),
                    Gap(2.h),
                    _label('Confirm password'),
                    const Gap(5),
                    _field(
                      hint: 'Re-enter your password',
                      obscure: obscure,
                      onChanged: (v) => confirm = v,
                    ),
                    Gap(4.h),
                    Align(
                      child: Button(onPressed: submit, text: 'Continue', colour: secondaryColour),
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

  Widget _label(String text) => Text(text, style: GoogleFonts.manrope(
        color: darkColor[3], fontWeight: FontWeight.bold,
      ));

  Widget _field({
    required String hint,
    required bool obscure,
    required ValueChanged<String> onChanged,
    Widget? trailing,
  }) {
    return TextFormField(
      obscureText: obscure,
      keyboardType: TextInputType.visiblePassword,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(Icons.lock_outline, color: darkColor[4]),
        suffixIcon: trailing,
      ),
      onChanged: (v) => onChanged(v.trim()),
    );
  }
}
