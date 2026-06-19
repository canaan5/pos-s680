import 'package:flutter/material.dart';

/// Business app color palette.
///
/// Inherits the core Cashbridge brand tokens and extends with
/// business-specific semantic colors (deeper blues, professional tones).
class AppColors {
  AppColors._();

  // ─── Neutrals (shared with personal app) ───
  static const Color neutralDefault = Color(0xFF010101);
  static const Color neutral800 = Color(0xFF343434);
  static const Color neutral700 = Color(0xFF555555);
  static const Color neutral600 = Color(0xFF585859);
  static const Color neutral500 = Color(0xFF717172);
  static const Color neutral400 = Color(0xFF7C7C7D);
  static const Color neutral300 = Color(0xFF969697);
  static const Color neutral200 = Color(0xFFA7A7A8);
  static const Color neutral100 = Color(0xFFC3C3C3);
  static const Color neutral50 = Color(0xFFD6D6D7);
  static const Color neutral25 = Color(0xFFF2F2F2);
  static const Color neutral15 = Color(0xFFF7F7F7);
  static const Color neutralWhite = Color(0xFFFFFFFF);

  // ─── Status ───
  static const Color successDefault = Color(0xFF00B05C);
  static const Color success900 = Color(0xFF004A27);
  static const Color success800 = Color(0xFF006133);
  static const Color success700 = Color(0xFF007D41);
  static const Color success600 = Color(0xFF00A054);
  static const Color success500 = Color(0xFF00B05C);
  static const Color success50 = Color(0xFFE6F7EF);

  // ─── Info ───
  static const Color info50 = Color(0xFFEBF3FE);
  static const Color info100 = Color(0xFFC2D8FC);
  static const Color info200 = Color(0xFFA5C6FB);
  static const Color info300 = Color(0xFF7CABF9);
  static const Color info400 = Color(0xFF629BF8);
  static const Color info500 = Color(0xFF3B82F6);
  static const Color info600 = Color(0xFF3676E0);
  static const Color info700 = Color(0xFF2A5CAF);
  static const Color info800 = Color(0xFF204887);
  static const Color info900 = Color(0xFF193767);
  static const Color infoDefault = Color(0xFF3676E0);

  // ─── Warning (Semantics - Yellow) ───
  static const Color warningDefault = Color(0xFFFFB800);
  static const Color warning50 = Color(0xFFFFF8E6);
  static const Color warning100 = Color(0xFFFFE9B0);
  static const Color warning200 = Color(0xFFFFDE8A);
  static const Color warning300 = Color(0xFFFFCF54);
  static const Color warning400 = Color(0xFFFFC633);
  static const Color warning500 = Color(0xFFFFB800);
  static const Color warning600 = Color(0xFFE8A700);
  static const Color warning700 = Color(0xFFB58300);
  static const Color warning800 = Color(0xFF8C6500);
  static const Color warning900 = Color(0xFF6B4D00);

  // ─── Error (Semantics - Red) ───
  static const Color error50 = Color(0xFFFBE6E8);
  static const Color error100 = Color(0xFFF2B0B9);
  static const Color error200 = Color(0xFFEC8A97);
  static const Color error300 = Color(0xFFE45467);
  static const Color error400 = Color(0xFFDE3349);
  static const Color error500 = Color(0xFFD6001C);
  static const Color error600 = Color(0xFFC30019);
  static const Color error700 = Color(0xFF980014);
  static const Color error800 = Color(0xFF76000F);
  static const Color error900 = Color(0xFF5A000C);

  // ─── Brand Colors (Primary - Cashbridge Orange) ───
  static const Color primaryDefault = Color(0xFFEC3F13);
  static const Color primary50 = Color(0xFFFDECE7);
  static const Color primary100 = Color(0xFFF9C3B6);
  static const Color primary200 = Color(0xFFF6A792);
  static const Color primary300 = Color(0xFFF27E61);
  static const Color primary400 = Color(0xFFF06542);
  static const Color primary500 = Color(0xFFEC3F13);
  static const Color primary600 = Color(0xFFD73911);
  static const Color primary700 = Color(0xFFA82D0D);
  static const Color primary800 = Color(0xFF82230A);
  static const Color primary900 = Color(0xFF631A08);

  // ─── Brand Colors (Secondary - Cashbridge DarkBlue) ───
  static const Color secondaryDefault = Color(0xFF0F172A);
  static const Color secondary50 = Color(0xFFE7E8EA);
  static const Color secondary100 = Color(0xFFB5B7BD);
  static const Color secondary200 = Color(0xFF91949D);
  static const Color secondary300 = Color(0xFF5E6470);
  static const Color secondary400 = Color(0xFF3F4555);
  static const Color secondary500 = Color(0xFF0F172A);
  static const Color secondary600 = Color(0xFF0E1526);
  static const Color secondary700 = Color(0xFF0B101E);
  static const Color secondary800 = Color(0xFF080D17);
  static const Color secondary900 = Color(0xFF060A12);

  // ─── Business Accent (Professional Blue) ───
  static const Color businessBlue = Color(0xFF1E3A5F);
  static const Color businessBlueLight = Color(0xFF2A5080);
  static const Color businessBlueDark = Color(0xFF0F1E33);

  // ─── Secondary Accents (Cashbridge Yellow) ───
  static const Color accentDefault = Color(0xFFFFB300);
  static const Color accent50 = Color(0xFFFFF7E6);
  static const Color accent100 = Color(0xFFFFE7B0);
  static const Color accent200 = Color(0xFFFFDC8A);
  static const Color accent300 = Color(0xFFFFCC54);
  static const Color accent400 = Color(0xFFFFC233);
  static const Color accent500 = Color(0xFFFFB300);
  static const Color accent600 = Color(0xFFE8A300);
  static const Color accent700 = Color(0xFFB57F00);
  static const Color accent800 = Color(0xFF8C6200);
  static const Color accent900 = Color(0xFF6B4B00);

  // ─── KF Black (full ramp) ───
  static const Color kfBlack50 = Color(0xFFE6E6E6);
  static const Color kfBlack100 = Color(0xFFB0B0B0);
  static const Color kfBlack200 = Color(0xFF8A8A8A);
  static const Color kfBlack300 = Color(0xFF555555);
  static const Color kfBlack400 = Color(0xFF343434);
  static const Color kfBlack500 = Color(0xFF010101);

  // ─── Semantic Roles ───
  static const Color labelPrimary = Color(0xFF000000);
  static const Color iconOnSurface = Color(0xFF131503);
  static const Color iconWarning = Color(0xFFD97706);
  static const Color navBorder = Color(0xFFF4F4FE);
  static const Color textDisabled = Color(0xFF969697);

  // ─── Component Specific ───
  static const Color quickActionBg = Color(0xFFA44830);
  static const Color referBannerBg = Color(0xFF0F172A);
  static const Color txCreditBg = Color(0xFFFFE2D1);
  static const Color txDebitBg = Color(0xFFE54009);
  static const Color txDebitInner = Color(0xFFDF4308);
  static const Color barrierColor = Color(0xFF00151F);

  // ─── Base ───
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF010101);

  // ─── Semantic aliases (text / surface / status) ───
  static const Color textHeading = neutralDefault;
  static const Color textBody = neutral600;
  static const Color textSecondary = neutral500;
  static const Color textOnAction = neutralWhite;
  static const Color textSuccess = success700;
  static const Color surfaceSuccess = success50;
  static const Color errorDefault = error500;
  static const Color iconSecondary = neutral500;

  // ─── Plural-named aliases (mirror personal app conventions) ───
  static const Color neutralsWhite = neutralWhite;
  static const Color neutrals25 = neutral25;
  static const Color neutrals200 = neutral200;

  // ─── Info aliases used in staff screens ───
  static const Color information50 = info50;
  static const Color information800 = info800;
}
