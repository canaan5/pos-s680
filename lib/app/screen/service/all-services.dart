import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kashpay_pos/app/provider/app.dart';
import 'package:kashpay_pos/app/provider/payment.dart';
import 'package:kashpay_pos/app/utils/app-colors.dart';
import 'package:kashpay_pos/app/utils/app.dart';
import 'package:kashpay_pos/app/utils/ui.dart';
import 'package:kashpay_pos/app/widget/app-nav-bar.dart';
import 'package:kashpay_pos/app/widget/menu-tile.dart';

/// Full-screen catalogue of services, replacing the old half-height grid
/// bottom-sheet. Each row is a descriptive [MenuTile] (icon, title and a
/// one-line description) for clearer, larger touch targets on the terminal.
class AllServicesScreen extends ConsumerWidget {
  const AllServicesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = ref.watch(appProvider.notifier).isDark();

    if (isDark) {
      AppUtil.setBarColor(colorType: 'dark');
    } else {
      AppUtil.setBarColor(colorType: 'light');
    }

    final services = UIUtil.services();

    return Scaffold(
      backgroundColor: isDark ? darkColor : const Color(0xFFF2F2F2),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AppNavBar(title: 'All Services'),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: isDark ? darkColor[9] : Colors.white,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Column(
                      children: [
                        for (int i = 0; i < services.length; i++) ...[
                          if (i > 0)
                            Divider(
                              height: 1,
                              thickness: 1,
                              indent: 16,
                              endIndent: 16,
                              color: isDark ? darkColor[8] : const Color(0xFFF2F2F2),
                            ),
                          MenuTile(
                            icon: services[i]['icon'] as String,
                            iconColor: services[i]['colour'] as Color,
                            title: services[i]['title'] as String,
                            description: services[i]['description'] as String?,
                            onTap: () => _open(context, ref, services[i]),
                          ),
                        ],
                      ],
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
