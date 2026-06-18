import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kashpay_pos/app/provider/app.dart';
import 'package:kashpay_pos/app/utils/app-colors.dart';
import 'package:kashpay_pos/app/utils/asset.dart';

/// A single descriptive menu row: a tinted icon chip, a title, an optional
/// one-line description and a trailing chevron. Shared by the full-screen
/// services list, the profile/settings menu and the transaction-pin menu so
/// every "list of choices" in the app reads the same way.
class MenuTile extends ConsumerWidget {
  const MenuTile({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.title,
    this.description,
    required this.onTap,
    this.trailing,
    this.iconBg,
  });

  /// SVG asset path for the leading icon.
  final String icon;
  final Color iconColor;
  final String title;

  /// Optional secondary line shown under the title.
  final String? description;
  final VoidCallback onTap;

  /// Overrides the default chevron when provided.
  final Widget? trailing;

  /// Overrides the leading chip background (defaults to a tint of [iconColor]).
  final Color? iconBg;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = ref.watch(appProvider.notifier).isDark();

    final Color titleColor = isDark ? darkColor[2]! : const Color(0xFF010101);
    final Color descColor = isDark ? darkColor[5]! : const Color(0xFF7C7C7D);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: iconBg ?? iconColor.withValues(alpha: isDark ? 0.18 : 0.12),
                borderRadius: BorderRadius.circular(13),
              ),
              alignment: Alignment.center,
              child: SvgPicture.asset(
                icon,
                width: 22,
                height: 22,
                colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: titleColor,
                    ),
                  ),
                  if (description != null && description!.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      description!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.inter(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w400,
                        color: descColor,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 10),
            trailing ??
                SvgPicture.asset(
                  Asset.right,
                  width: 18,
                  colorFilter: ColorFilter.mode(
                    isDark ? darkColor[5]! : darkColor[4]!,
                    BlendMode.srcIn,
                  ),
                ),
          ],
        ),
      ),
    );
  }
}
