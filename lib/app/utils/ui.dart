import 'package:kashpay_pos/app/utils/app-colors.dart';
import 'package:kashpay_pos/app/utils/asset.dart';


class UIUtil {
  /// Catalogue of bill/payment services, ordered by how often a POS operator
  /// reaches for them. Each entry carries a one-line [description] used by the
  /// full-screen "All Services" list and brand-aligned tints. The [bill] flag
  /// marks the bill-payment services (everything except cash-movement Cashout
  /// and Transfer) so the "Pay Bills" entry can show just those — see
  /// [billServices].
  static List<Map> services() {
    return [
      {'title': 'Cashout', 'slug': 'cashoutwithdrawal', 'icon': Asset.cashout, 'link': '/cashout', 'colour': primaryColour, 'description': 'Withdraw cash with a card', 'bill': false},
      {'title': 'Transfer', 'slug': 'banktransfer', 'icon': Asset.send, 'link': '/transfer', 'colour': tertiaryColour, 'description': 'Send money to any bank', 'bill': false},
      {'title': 'Airtime', 'slug': 'airtime', 'icon': Asset.airtime, 'link': '/airtime', 'colour': successColour, 'description': 'Top up any network', 'bill': true},
      {'title': 'Data', 'slug': 'internetdata', 'icon': Asset.data, 'link': '/data', 'colour': secondaryColour, 'description': 'Buy data bundles', 'bill': true},
      {'title': 'Power', 'slug': 'electricity', 'icon': Asset.electricity, 'link': '/electricity', 'colour': warningColour[7], 'description': 'Pay electricity bills', 'bill': true},
      {'title': 'TV', 'slug': 'cabletv', 'icon': Asset.tv, 'link': '/cable-tv', 'colour': errorColour, 'description': 'Renew your TV subscription', 'bill': true},
      // {'title': 'Betting', 'slug': 'airtime', 'icon': Asset.bet, 'link': '/betting', 'colour': errorColour[5], 'description': 'Fund your betting wallet', 'bill': true},
    ];
  }

  /// The bill-payment subset of [services] — Airtime, Data, Power, TV (and any
  /// future bills). Used by the home "Pay Bills" action so it lands on bills
  /// only, not the full catalogue (which also has Cashout/Transfer).
  static List<Map> billServices() =>
      services().where((s) => s['bill'] == true).toList();
}
