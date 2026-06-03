import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kashpay_pos/app/contract/i_user_facade.dart';
import 'package:kashpay_pos/app/di/service_locator.dart';
import 'package:kashpay_pos/app/env.dart';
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


// Device activation / authentication entry point. Replaces the legacy human
// password login. A delivered terminal:
//   • first boot — enters the one-time activation code (issued by admin at
//     provisioning) to bind itself to its terminals record, receiving a device
//     secret stored in secure storage;
//   • subsequent boots / re-auth — silently authenticates with the stored
//     serial + device secret (no human input).
// The operator PIN / biometry still gates app use locally after this.
class ActivationScreen extends ConsumerStatefulWidget {
  const ActivationScreen({super.key});

  @override
  ActivationState createState() => ActivationState();
}

class ActivationState extends ConsumerState<ActivationScreen> {

  final FlutterSecureStorage storage = const FlutterSecureStorage();

  String serial = '';
  String code = '';
  bool checking = true; // true while resolving serial + attempting silent auth

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 20), bootstrap);
  }

  // Resolve the hardware serial, then try a silent device-secret auth if this
  // terminal has already been activated. Falls back to the code form otherwise.
  Future<void> bootstrap() async {
    try {
      final deviceSerial = await UserProvider.methodChannel.invokeMethod('get-serial');
      serial = '$deviceSerial';
    } catch (_) {
      serial = '';
    }

    final secret = await storage.read(
      key: Prefs.deviceSecret,
      iOptions: AppUtil.getIOSOptions(),
      aOptions: AppUtil.getAndroidOptions(),
    );

    if (serial.isNotEmpty && secret != null && secret.isNotEmpty) {
      final ok = await ref.read(userProvider.notifier).authenticate(serial, secret);
      if (ok) {
        await ref.read(userProvider.notifier).onAuthenticated(ref);
        final next = await _nextRoute();
        if (mounted) context.go(next);
        return;
      }
    }

    if (mounted) setState(() => checking = false);
  }

  // After the hardware authenticates (activation or silent re-auth), decide the
  // next step from the terminal's onboarding state: no password → set it up;
  // password but no PIN → set the PIN; fully onboarded → straight to the
  // dashboard while the operator session is still valid, otherwise the login
  // gate. On a /me failure, fall back to the login gate (it self-heals to
  // set-password if no password is actually on record).
  Future<String> _nextRoute() async {
    final res = await getIt<IUserFacade>().me();
    bool passwordSet = true, pinSet = true;
    res.fold((_) {}, (env) {
      final data = (env['data'] ?? env) as Map;
      passwordSet = data['password_set'] == true;
      pinSet = data['pin_set'] == true;
    });
    if (!passwordSet) return '/set-password';
    if (!pinSet) return '/set-pin';
    // The device re-authenticated silently above; only re-prompt the operator
    // for their login password once their session window has lapsed (or they
    // explicitly logged out). This keeps them logged in across reboots.
    if (_operatorSessionValid()) return '/';
    return '/login';
  }

  // True while the operator's last login is still within ENV.operatorSessionTtl.
  bool _operatorSessionValid() {
    final at = Prefs.getInt(Prefs.loginAt, def: 0) ?? 0;
    if (at <= 0) return false;
    final age = DateTime.now().millisecondsSinceEpoch - at;
    return age >= 0 && age < ENV.operatorSessionTtl.inMilliseconds;
  }

  Future<void> submitActivation() async {
    if (serial.isEmpty) {
      AppDialog.showToast(context, ToastificationType.error, 'Could not read the device serial number');
      return;
    }
    if (code.trim().isEmpty) {
      AppDialog.showToast(context, ToastificationType.error, 'Enter the activation code');
      return;
    }

    ref.read(loadingProvider.notifier).show(context, "Activating terminal...");

    final payload = {'serial_number': serial, 'activation_code': code.trim()};

    await getIt<IUserFacade>().activate(payload: payload).then((response) {
      response.fold((failure) {
        ref.read(loadingProvider.notifier).hide(context);
        failure.map(
          serverError: (e) => AppDialog.showToast(context, ToastificationType.error, title: 'Activation failed', e.message),
          apiFailure: (e) => AppDialog.showToast(context, ToastificationType.error, title: 'Activation failed', e.message ?? 'Could not activate terminal'),
        );
      }, (envelope) async {
        final data = (envelope['data'] ?? envelope) as Map<String, dynamic>;
        await ref.read(userProvider.notifier).storeSession(data, serial);
        await ref.read(userProvider.notifier).onAuthenticated(ref);
        final next = await _nextRoute();
        if (!mounted) return;
        ref.read(loadingProvider.notifier).hide(context);
        // Freshly activated → onboarding starts at set-password.
        context.go(next);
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
          child: checking
              ? const Center(child: CircularProgressIndicator(color: Colors.white))
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Gap(15.h),
                    Center(child: Image.asset(Asset.logoWhite, height: 5.h)),
                    Expanded(
                      child: ListView(
                        children: [
                          Gap(6.h),
                          Text("Activate this terminal", style: GoogleFonts.manrope(
                            color: Colors.white, fontSize: 18.sp, fontWeight: FontWeight.bold,
                          )),
                          const Gap(8),
                          Text("Enter the one-time activation code issued for this device.", style: GoogleFonts.manrope(
                            color: darkColor[3], fontSize: 13.sp,
                          )),
                          Gap(3.h),
                          Text("Serial", style: GoogleFonts.manrope(
                            color: darkColor[3], fontWeight: FontWeight.bold,
                          )),
                          const Gap(5),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                            decoration: BoxDecoration(
                              color: Colors.white10,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(serial.isEmpty ? 'Unavailable' : serial, style: GoogleFonts.manrope(
                              color: Colors.white, fontWeight: FontWeight.w600,
                            )),
                          ),
                          Gap(2.h),
                          Text("Activation code", style: GoogleFonts.manrope(
                            color: darkColor[3], fontWeight: FontWeight.bold,
                          )),
                          const Gap(5),
                          TextFormField(
                            textInputAction: TextInputAction.done,
                            keyboardType: TextInputType.text,
                            textCapitalization: TextCapitalization.characters,
                            decoration: InputDecoration(
                              hintText: 'e.g. K7P4QX2M',
                              prefixIcon: Icon(Icons.vpn_key_outlined, color: darkColor[4]),
                            ),
                            onChanged: (value) => code = value.trim(),
                          ),
                          Gap(4.h),
                          Align(
                            alignment: Alignment.center,
                            child: Button(
                              onPressed: () => submitActivation(),
                              text: "Activate",
                              colour: secondaryColour,
                            ),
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
