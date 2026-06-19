import 'package:flutter/material.dart';
import '../theme/icons.dart';

/// Maps telco/network provider names to local asset icon paths and brand colors.
class NetworkIconHelper {
  NetworkIconHelper._();

  /// Returns icon path + brand color for a network provider name.
  /// Falls back to null if no match is found.
  static NetworkIconInfo? getIconInfo(String networkName) {
    final name = networkName.toLowerCase().trim();
    for (final entry in _matchers) {
      if (entry.matches(name)) return entry.info;
    }
    return null;
  }

  static final List<_NetworkMatcher> _matchers = [
    _NetworkMatcher(
      ['mtn'],
      NetworkIconInfo(
        assetPath: AppIcons.mtn,
        brandColor: const Color(0xFFFFCC00),
        bgColor: Color(0x33FFCC00),
      ),
    ),
    _NetworkMatcher(
      ['glo'],
      NetworkIconInfo(
        assetPath: AppIcons.glo,
        brandColor: const Color(0xFF56B148),
        bgColor: Color(0x1A56B148),
      ),
    ),
    _NetworkMatcher(
      ['airtel'],
      NetworkIconInfo(
        assetPath: AppIcons.airtel,
        brandColor: const Color(0xFFDB0914),
        bgColor: Color(0x1ADB0914),
      ),
    ),
    _NetworkMatcher(
      ['9mobile', '9 mobile', 'etisalat'],
      NetworkIconInfo(
        assetPath: AppIcons.nineMobile,
        brandColor: const Color(0xFF006E53),
        bgColor: Color(0x1A006E53),
      ),
    ),
  ];
}

class NetworkIconInfo {
  final String assetPath;
  final Color brandColor;
  final Color bgColor;

  const NetworkIconInfo({
    required this.assetPath,
    required this.brandColor,
    required this.bgColor,
  });
}

class _NetworkMatcher {
  final List<String> keywords;
  final NetworkIconInfo info;

  const _NetworkMatcher(this.keywords, this.info);

  bool matches(String name) => keywords.any((kw) => name.contains(kw));
}
