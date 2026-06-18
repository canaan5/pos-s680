import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../provider/app.dart';
import '../../../provider/user.dart';
import '../../../utils/app-colors.dart';
import '../../../utils/app.dart';
import '../../../utils/asset.dart';
import '../../../widget/app-nav-bar.dart';
import '../../../widget/menu-tile.dart';


class PinScreen extends ConsumerStatefulWidget {
  const PinScreen({super.key});

  @override
  PinScreenState createState() => PinScreenState();
}

class PinScreenState extends ConsumerState<PinScreen> {
  @override
  Widget build(BuildContext context) {
    final isDark = ref.watch(appProvider.notifier).isDark();

    AppUtil.setBarColor(colorType: isDark ? 'dark' : 'light');

    return Scaffold(
      backgroundColor: isDark ? darkColor : const Color(0xFFF2F2F2),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AppNavBar(title: 'Transaction PIN'),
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
                    child: MenuTile(
                      icon: Asset.key,
                      iconColor: primaryColour,
                      title: 'Change PIN',
                      description: 'Update your 4-digit transaction PIN',
                      onTap: () {
                        ref.read(userProvider.notifier).onPinScreen('changePin');
                        context.push('/pin/change-pin');
                      },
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
}
