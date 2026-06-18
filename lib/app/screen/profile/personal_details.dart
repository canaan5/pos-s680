import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kashpay_pos/app/provider/user.dart';
import 'package:kashpay_pos/app/utils/app-colors.dart';
import 'package:kashpay_pos/app/utils/app-dialog.dart';
import 'package:kashpay_pos/app/utils/app.dart';
import 'package:kashpay_pos/app/widget/app-nav-bar.dart';
import 'package:toastification/toastification.dart';

import '../../provider/app.dart';


class PersonalDetailsScreen extends ConsumerStatefulWidget {
  const PersonalDetailsScreen({super.key});

  @override
  ProfileEditScreenState createState() => ProfileEditScreenState();
}

class ProfileEditScreenState extends ConsumerState<PersonalDetailsScreen> {
  @override
  Widget build(BuildContext context) {
    final isDark = ref.watch(appProvider.notifier).isDark();

    AppUtil.setBarColor(colorType: isDark ? 'dark' : 'light');

    final user = ref.watch(userProvider);

    final rows = <_Detail>[
      _Detail('Full Name', user.name),
      _Detail('Account Number', user.accountNumber, copyable: true),
      _Detail('Email', user.email),
      _Detail('Phone Number', user.phone),
      _Detail('Address', user.address),
    ];

    return Scaffold(
      backgroundColor: isDark ? darkColor : const Color(0xFFF2F2F2),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AppNavBar(title: 'Personal Details'),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: isDark ? darkColor[9] : Colors.white,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      children: [
                        for (int i = 0; i < rows.length; i++) ...[
                          if (i > 0)
                            Divider(
                              height: 1,
                              thickness: 1,
                              color: isDark ? darkColor[8] : const Color(0xFFF2F2F2),
                            ),
                          _row(context, rows[i], isDark),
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

  Widget _row(BuildContext context, _Detail detail, bool isDark) {
    final value = detail.value.trim().isEmpty ? '—' : detail.value.trim();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            detail.label,
            style: GoogleFonts.inter(
              fontSize: 13,
              fontWeight: FontWeight.w400,
              color: isDark ? darkColor[5] : const Color(0xFF7C7C7D),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isDark ? darkColor[2] : const Color(0xFF010101),
              ),
            ),
          ),
          if (detail.copyable && value != '—') ...[
            const SizedBox(width: 8),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                Clipboard.setData(ClipboardData(text: value));
                AppDialog.showToast(
                  context,
                  ToastificationType.success,
                  '${detail.label} copied',
                );
              },
              child: const Icon(Icons.copy_rounded, size: 16, color: primaryColour),
            ),
          ],
        ],
      ),
    );
  }
}

class _Detail {
  const _Detail(this.label, this.value, {this.copyable = false});

  final String label;
  final String value;
  final bool copyable;
}
