import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:simple_shadow/simple_shadow.dart';
import 'package:toastification/toastification.dart';

import '../provider/app.dart';
import '../utils/app-colors.dart';
import '../utils/app-dialog.dart';
import '../utils/asset.dart';

class WalletCard extends ConsumerWidget {
  final dynamic user;
  final bool balanceHidden;
  final bool loading;
  final VoidCallback onToggleBalance;
  final VoidCallback onRefresh;

  const WalletCard({
    super.key,
    required this.user,
    required this.balanceHidden,
    required this.loading,
    required this.onToggleBalance,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final app = ref.watch(appProvider);
    final cFormatter = NumberFormat.simpleCurrency(name: 'NGN', decimalDigits: 2);

    return SimpleShadow(
      opacity: .2,
      color: darkColor,
      offset: const Offset(1, 3),
      sigma: 1.5,
      child: Container(
        padding: const EdgeInsets.only(top: 20, left: 20, right: 20, bottom: 15),
        decoration: BoxDecoration(
          color: primaryColour,
          borderRadius: BorderRadius.circular(15),
          image: const DecorationImage(
            image: AssetImage(Asset.cardBg),
            fit: BoxFit.fitWidth
          )
        ),
        child: Column(
          children: [
            _buildBalanceSection(context, app, user, cFormatter),
            Gap(4.h),
            _buildAccountSection(context, app, user),
          ],
        ),
      ),
    );
  }

  Widget _buildBalanceSection(BuildContext context, app, user, NumberFormat cFormatter) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Semantics(
              label: balanceHidden ? 'Account balance: ${cFormatter.format(user.balance)}' : 'Account balance hidden',
              button: true,
              child: GestureDetector(
                onTap: onToggleBalance,
                child: Text(
                  !balanceHidden ? '₦-------' : cFormatter.format(user.balance),
                  style: GoogleFonts.inter(
                    color: app.theme == ThemeMode.dark ? darkColor[1] : Colors.white,
                    fontSize: 22.sp,
                    letterSpacing: 1.2,
                    height: 0,
                    fontWeight: FontWeight.w700
                  )
                ),
              ),
            ),
            Expanded(
              child: GestureDetector(
                onTap: onToggleBalance,
                child: Container(
                  padding: const EdgeInsets.all(10),
                  alignment: Alignment.centerLeft,
                  child: SvgPicture.asset(
                    Asset.eyeOff,
                    width: 4.w,
                    colorFilter: ColorFilter.mode(Colors.white.withValues(alpha: 0.5), BlendMode.srcIn)
                  )
                )
              ),
            ),
            if (loading)
              const SpinKitSpinningLines(
                color: yellowColour,
                size: 20,
              ),
            if (!loading)
              GestureDetector(
                onTap: onRefresh,
                child: const Icon(Icons.refresh, color: Colors.white),
              )
          ],
        ),
        Text('Account balance',
          style: GoogleFonts.manrope(
            color: secondaryColour[2],
            fontSize: 12.sp,
            letterSpacing: 2
          )
        ),
      ],
    );
  }

  Widget _buildAccountSection(BuildContext context, app, user) {
    return Row(
      children: [
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(user.bank,
                style: GoogleFonts.manrope(
                  color: secondaryColour[2],
                  fontSize: 13.sp,
                  letterSpacing: 1.3
                )
              ),
              Gap(.5.h),
              GestureDetector(
                onTap: () => _copyAccountNumber(context, user.accountNumber),
                child: Text(user.accountNumber,
                  style: GoogleFonts.manrope(
                    color: app.theme == ThemeMode.dark ? darkColor[1] : Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 17.sp,
                    letterSpacing: 1,
                    height: 1
                  )
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: InkWell(
            onTap: () => context.push('/transfer'),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 18),
              decoration: const BoxDecoration(
                color: secondaryColour,
                borderRadius: BorderRadius.only(
                  topRight: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                  bottomLeft: Radius.circular(20),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SvgPicture.asset(Asset.send, colorFilter: ColorFilter.mode(darkColor[8] ?? darkColor, BlendMode.srcIn), width: 22),
                  Gap(2.w),
                  Text("Send Money",
                    style: GoogleFonts.manrope(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.bold,
                      color: darkColor[8]
                    )
                  )
                ],
              )
            ),
          ),
        ),
      ],
    );
  }

  void _copyAccountNumber(BuildContext context, String accountNumber) {
    Clipboard.setData(ClipboardData(text: accountNumber));
    AppDialog.showToast(context, ToastificationType.success, "Account number copied to clipboard");
  }
}
