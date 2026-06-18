import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kashpay_pos/app/provider/app.dart';
import 'package:kashpay_pos/app/utils/app-colors.dart';

/// Shared form primitives for the rebranded service screens (transfer, airtime,
/// data, cable-tv, electricity, betting). They mirror the Cashbridge Business
/// form aesthetic — grey-filled rounded-12 input shells with a ClashDisplay
/// label above — and reuse the exact surface tokens the rebranded Cashout
/// screen uses, so every service screen reads as one brand family in both
/// light and dark themes.

/// Field label — ClashDisplay 14/w600, theme-aware. Matches Cashout's
/// `_sectionLabel`.
class FieldLabel extends ConsumerWidget {
  const FieldLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final light = ref.watch(appProvider).theme == ThemeMode.light;
    return Text(
      text,
      style: TextStyle(
        fontFamily: 'ClashDisplay',
        fontSize: 14,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.2,
        color: light ? const Color(0xFF010101) : darkColor[2],
      ),
    );
  }
}

/// Grey-filled rounded container that wraps an input child (a borderless
/// TextField, a selector row, etc.). The fill/border tokens are identical to
/// Cashout's unselected account chip, so inputs sit on the same surface across
/// the service flows. Pass [onTap] to make the whole shell a tap target (used
/// for dropdown-style selectors).
class FieldShell extends ConsumerWidget {
  const FieldShell({
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.symmetric(horizontal: 16),
    super.key,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final light = ref.watch(appProvider).theme == ThemeMode.light;
    final shell = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: light ? const Color(0xFFF1F1F1) : darkColor[9],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: (light ? const Color(0xFFE6E6E6) : darkColor[8]) as Color,
          width: 1,
        ),
      ),
      child: child,
    );

    if (onTap == null) return shell;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: shell,
    );
  }
}

/// Borderless [InputDecoration] for text inputs that live inside a [FieldShell].
/// Strips the global theme's underline/fill so the shell provides the surface.
InputDecoration serviceInputDecoration(
  BuildContext context, {
  required String hint,
  Widget? suffixIcon,
  Widget? prefixIcon,
}) {
  final light = Theme.of(context).brightness == Brightness.light;
  return InputDecoration(
    hintText: hint,
    counterText: '',
    filled: false,
    border: InputBorder.none,
    enabledBorder: InputBorder.none,
    focusedBorder: InputBorder.none,
    isDense: true,
    contentPadding: const EdgeInsets.symmetric(vertical: 14),
    suffixIcon: suffixIcon,
    prefixIcon: prefixIcon,
    hintStyle: GoogleFonts.inter(
      fontSize: 14,
      color: light ? const Color(0xFF999999) : darkColor[5],
    ),
  );
}
