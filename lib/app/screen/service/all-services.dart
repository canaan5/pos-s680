import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:kashpay_pos/app/provider/app.dart';
import 'package:kashpay_pos/app/provider/payment.dart';
import 'package:kashpay_pos/app/utils/app-colors.dart';
import 'package:kashpay_pos/app/utils/app.dart';
import 'package:kashpay_pos/app/utils/asset.dart';
import 'package:kashpay_pos/app/utils/ui.dart';

/// Full-screen service catalogue, mirroring the Cashbridge Business app's
/// `BillsPage`: a 2-column grid of white cards (tinted icon, title and a
/// one-line description) on the neutral background.
class AllServicesScreen extends ConsumerWidget {
  const AllServicesScreen({super.key, this.billsOnly = false});

  /// When true, only the bill-payment services are shown and the header reads
  /// "Pay Bills" — used by the home "Pay Bills" action. The default (false)
  /// shows the full catalogue under "All Services".
  final bool billsOnly;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = ref.watch(appProvider.notifier).isDark();

    AppUtil.setBarColor(colorType: isDark ? 'dark' : 'light');

    final services = billsOnly ? UIUtil.billServices() : UIUtil.services();

    return Scaffold(
      backgroundColor: isDark ? darkColor : const Color(0xFFF2F2F2),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _header(context, isDark, billsOnly),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.3,
                ),
                itemCount: services.length,
                itemBuilder: (_, i) => _tile(context, ref, services[i], isDark),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _header(BuildContext context, bool isDark, bool billsOnly) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () => context.canPop() ? context.pop() : context.go('/'),
            behavior: HitTestBehavior.opaque,
            child: SvgPicture.asset(
              Asset.arrowLeft,
              width: 24,
              height: 24,
              colorFilter: ColorFilter.mode(
                isDark ? darkColor[2]! : const Color(0xFF010101),
                BlendMode.srcIn,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            billsOnly ? 'Pay Bills' : 'All Services',
            style: TextStyle(
              fontFamily: 'ClashDisplay',
              fontSize: 22,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.48,
              color: isDark ? darkColor[2] : const Color(0xFF010101),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            billsOnly
                ? 'Airtime, data, power and TV'
                : 'Cash out, transfer and pay bills',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w400,
              color: isDark ? darkColor[5] : const Color(0xFF7C7C7D),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tile(BuildContext context, WidgetRef ref, Map service, bool isDark) {
    final Color tint = service['colour'] as Color;

    return GestureDetector(
      onTap: () => _open(context, ref, service),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isDark ? darkColor[9] : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark ? darkColor[8]! : const Color(0xFFF2F2F2),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: tint.withValues(alpha: isDark ? 0.18 : 0.10),
                borderRadius: BorderRadius.circular(12),
              ),
              child: SvgPicture.asset(
                service['icon'] as String,
                width: 24,
                height: 24,
                colorFilter: ColorFilter.mode(tint, BlendMode.srcIn),
              ),
            ),
            Flexible(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    service['title'] as String,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.2,
                      color: isDark ? darkColor[2] : const Color(0xFF010101),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    (service['description'] as String?) ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: isDark ? darkColor[5] : const Color(0xFF7C7C7D),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _open(BuildContext context, WidgetRef ref, Map service) {
    // Reset any in-flight payment, stamp the chosen service, then navigate —
    // mirrors the home quick-actions so the destination screen opens clean.
    ref.invalidate(paymentProvider);
    ref.read(paymentProvider.notifier).onService(
          service['title'] as String,
          service['slug'] as String,
        );
    context.push(service['link'] as String);
  }
}
