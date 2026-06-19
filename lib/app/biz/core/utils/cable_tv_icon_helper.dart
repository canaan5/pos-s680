import 'package:flutter/material.dart';
import '../theme/icons.dart';

/// Maps cable TV provider names to local asset icon paths and brand colors.
class CableTvIconHelper {
  CableTvIconHelper._();

  static CableTvIconInfo? getIconInfo(String providerName) {
    final name = providerName.toLowerCase().trim();
    for (final entry in _matchers) {
      if (entry.matches(name)) return entry.info;
    }
    return null;
  }

  static final List<_CableTvMatcher> _matchers = [
    _CableTvMatcher(
      ['dstv'],
      CableTvIconInfo(
        assetPath: AppIcons.dstv,
        brandColor: const Color(0xFF007DC5),
        bgColor: Color(0x33189CDD),
      ),
    ),
    _CableTvMatcher(
      ['gotv'],
      CableTvIconInfo(
        assetPath: AppIcons.gotv,
        brandColor: const Color(0xFFEA3827),
        bgColor: Color(0x1AEA3827),
      ),
    ),
    _CableTvMatcher(
      ['startimes', 'star times'],
      CableTvIconInfo(
        assetPath: AppIcons.starttimes,
        brandColor: const Color(0xFFF37521),
        bgColor: Color(0x1AF37521),
      ),
    ),
  ];
}

class CableTvIconInfo {
  final String assetPath;
  final Color brandColor;
  final Color bgColor;

  const CableTvIconInfo({
    required this.assetPath,
    required this.brandColor,
    required this.bgColor,
  });
}

class _CableTvMatcher {
  final List<String> keywords;
  final CableTvIconInfo info;

  const _CableTvMatcher(this.keywords, this.info);

  bool matches(String name) => keywords.any((kw) => name.contains(kw));
}
