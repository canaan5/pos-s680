import '../theme/icons.dart';

/// Maps bank names to local asset icon paths.
/// Falls back to [AppIcons.bankIcon] (SVG) when no match is found.
class BankIconHelper {
  BankIconHelper._();

  /// Returns the local asset path for a bank, or `null` if no icon exists.
  /// Use [AppIcons.bankIcon] as fallback for SVG rendering.
  static String? getIconPath(String bankName) {
    final name = bankName.toLowerCase().trim();

    for (final entry in _bankMatchers) {
      if (entry.matches(name)) return entry.assetPath;
    }
    return null;
  }

  static final List<_BankMatcher> _bankMatchers = [
    _BankMatcher(['opay'], AppIcons.opay),
    _BankMatcher(['palmpay'], AppIcons.palmpay),
    _BankMatcher(['access'], AppIcons.accessBank),
    _BankMatcher(['zenith'], AppIcons.zenithBank),
    _BankMatcher(['gtbank', 'guaranty'], AppIcons.gtBank),
    _BankMatcher(['first bank'], AppIcons.firstBank),
    _BankMatcher(['uba', 'united bank for africa'], AppIcons.uba),
    _BankMatcher(['stanbic'], AppIcons.stanbic),
    _BankMatcher(['fidelity'], AppIcons.fidelity),
    _BankMatcher(['providus'], AppIcons.providus),
    _BankMatcher(['ecobank'], AppIcons.ecobank),
    _BankMatcher(['polaris'], AppIcons.polaris),
    _BankMatcher(['union bank'], AppIcons.unionBank),
    _BankMatcher(['sterling'], AppIcons.sterling),
    _BankMatcher(['keystone'], AppIcons.keystoneBank),
    _BankMatcher(['kuda'], AppIcons.kudaBank),
    _BankMatcher(['moniepoint'], AppIcons.moniepoint),
    _BankMatcher(['rubies'], AppIcons.rubiesMfb),
    _BankMatcher(['fcmb', 'first city'], AppIcons.fcmb),
    _BankMatcher(['9psb', '9 payment', 'nine payment'], AppIcons.ninePsb),
    _BankMatcher(['dot microfinance', 'dot mfb'], AppIcons.dotMfb),
    _BankMatcher(['fairmoney'], AppIcons.fairMoneyMfb),
    _BankMatcher(['globus'], AppIcons.globusBank),
    _BankMatcher(['standard chartered'], AppIcons.standardChartered),
    _BankMatcher(['titan trust'], AppIcons.titanTrust),
    _BankMatcher(['unity'], AppIcons.unityBank),
    _BankMatcher(['vfd'], AppIcons.vfdMfb),
    _BankMatcher(['taj'], AppIcons.tajBank),
    _BankMatcher(['paystack'], AppIcons.paystackTitan),
    _BankMatcher(['jaiz'], AppIcons.jaizBank),
    _BankMatcher(['parallex', 'parallax'], AppIcons.parallexBank),
    _BankMatcher(['safe haven'], AppIcons.safeHavenMfb),
    _BankMatcher(['wema'], AppIcons.wemaBank),
    _BankMatcher(['cashbridge'], AppIcons.cashbridgeLogoIcon),
  ];
}

class _BankMatcher {
  final List<String> keywords;
  final String assetPath;

  const _BankMatcher(this.keywords, this.assetPath);

  bool matches(String bankName) {
    return keywords.any((kw) => bankName.contains(kw));
  }
}
