import 'package:kashpay_pos/app/utils/app-colors.dart';
import 'package:kashpay_pos/app/utils/asset.dart';


class UIUtil {
  /// Catalogue of bill/payment services, ordered by how often a POS operator
  /// reaches for them. Each entry carries a one-line [description] used by the
  /// full-screen "All Services" list and brand-aligned tints.
  static List<Map> services() {
    return [
      {'title': 'Cashout', 'slug': 'cashoutwithdrawal', 'icon': Asset.cashout, 'link': '/cashout', 'colour': primaryColour, 'description': 'Withdraw cash with a card'},
      {'title': 'Transfer', 'slug': 'banktransfer', 'icon': Asset.send, 'link': '/transfer', 'colour': tertiaryColour, 'description': 'Send money to any bank'},
      {'title': 'Airtime', 'slug': 'airtime', 'icon': Asset.airtime, 'link': '/airtime', 'colour': successColour, 'description': 'Top up any network'},
      {'title': 'Data', 'slug': 'internetdata', 'icon': Asset.data, 'link': '/data', 'colour': secondaryColour, 'description': 'Buy data bundles'},
      {'title': 'Power', 'slug': 'electricity', 'icon': Asset.electricity, 'link': '/electricity', 'colour': warningColour[7], 'description': 'Pay electricity bills'},
      {'title': 'TV', 'slug': 'cabletv', 'icon': Asset.tv, 'link': '/cable-tv', 'colour': errorColour, 'description': 'Renew your TV subscription'},
      // {'title': 'Betting', 'slug': 'airtime', 'icon': Asset.bet, 'link': '/betting', 'colour': errorColour[5]},
    ];
  }
}
