import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kashpay_pos/app/contract/i_user_facade.dart';
import 'package:kashpay_pos/app/di/service_locator.dart';
import 'package:kashpay_pos/app/prefs.dart';
import 'package:kashpay_pos/app/provider/app.dart';
import 'package:kashpay_pos/app/provider/loading.dart';
import 'package:kashpay_pos/app/utils/app-colors.dart';
import 'package:kashpay_pos/app/utils/app-dialog.dart';
import 'package:kashpay_pos/app/utils/app.dart';
import 'package:kashpay_pos/app/utils/asset.dart';
import 'package:kashpay_pos/app/widget/button.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:toastification/toastification.dart';

// Step 2 of post-activation onboarding: the operator sets the 4-digit
// transaction PIN (registered with the backend AND cached locally so the
// existing transaction-confirm flow can verify it fast/offline). Next → Login.
class SetTransactionPinScreen extends ConsumerStatefulWidget {
  const SetTransactionPinScreen({super.key});

  @override
  SetTransactionPinState createState() => SetTransactionPinState();
}

class SetTransactionPinState extends ConsumerState<SetTransactionPinScreen> {
  String pin = '';
  String confirm = '';

  Future<void> submit() async {
    if (pin.length != 4) {
      AppDialog.showToast(context, ToastificationType.error, 'PIN must be 4 digits');
      return;
    }
    if (pin != confirm) {
      AppDialog.showToast(context, ToastificationType.error, 'PINs do not match');
      return;
    }

    ref.read(loadingProvider.notifier).show(context, 'Setting transaction PIN...');

    await getIt<IUserFacade>().setPin(payload: {'pin': pin}).then((response) {
      response.fold((failure) {
        ref.read(loadingProvider.notifier).hide(context);
        failure.map(
          serverError: (e) => AppDialog.showToast(context, ToastificationType.error, title: 'Could not set PIN', e.message),
          apiFailure: (e) => AppDialog.showToast(context, ToastificationType.error, title: 'Could not set PIN', e.message ?? 'Please try again'),
        );
      }, (_) async {
        // Cache locally for the transaction-confirm flow (Prefs.pin) so a money
        // action doesn't need a round-trip; the backend copy is the registry.
        const storage = FlutterSecureStorage();
        await storage.write(
          key: Prefs.pin,
          value: pin,
          iOptions: AppUtil.getIOSOptions(),
          aOptions: AppUtil.getAndroidOptions(),
        );
        if (!mounted) return;
        ref.read(loadingProvider.notifier).hide(context);
        context.go('/login');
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
                    Text('Set your transaction PIN', style: GoogleFonts.manrope(
                      color: Colors.white, fontSize: 18.sp, fontWeight: FontWeight.bold,
                    )),
                    const Gap(8),
                    Text('A 4-digit PIN you’ll enter to authorize cashouts and transfers.', style: GoogleFonts.manrope(
                      color: darkColor[3], fontSize: 13.sp,
                    )),
                    Gap(3.h),
                    _label('Transaction PIN'),
                    const Gap(5),
                    _pinField(hint: 'Enter 4-digit PIN', onChanged: (v) => pin = v),
                    Gap(2.h),
                    _label('Confirm PIN'),
                    const Gap(5),
                    _pinField(hint: 'Re-enter PIN', onChanged: (v) => confirm = v),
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

  Widget _pinField({required String hint, required ValueChanged<String> onChanged}) {
    return TextFormField(
      obscureText: true,
      keyboardType: TextInputType.number,
      maxLength: 4,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      style: const TextStyle(color: Colors.white, letterSpacing: 8),
      decoration: InputDecoration(
        counterText: '',
        hintText: hint,
        hintStyle: TextStyle(color: darkColor[4], letterSpacing: 0),
        prefixIcon: Icon(Icons.pin_outlined, color: darkColor[4]),
      ),
      onChanged: (v) => onChanged(v.trim()),
    );
  }
}
