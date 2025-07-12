import 'package:kashpay_pos/app/utils/app-colors.dart';
import 'package:kashpay_pos/app/utils/asset.dart';


class UIUtil {
  static List<Map> services() {
    return [
      {'title': 'Airtime', 'slug': 'airtime', 'icon': Asset.call, 'link': '/airtime', 'colour': tertiaryColour},
      {'title': 'Data', 'slug': 'internetdata', 'icon': Asset.wifi, 'link': '/data', 'colour': primaryColour},
      {'title': 'Cashout', 'slug': 'cashoutwithdrawal', 'icon': Asset.cashout, 'link': '/cashout', 'colour': blueColour},
      {'title': 'Power', 'slug': 'electricity', 'icon': Asset.bulb, 'link': '/electricity', 'colour': secondaryColour},
      {'title': 'TV', 'slug': 'cabletv', 'icon': Asset.tv, 'link': '/cable-tv', 'colour': errorColour},
      {'title': 'Transfer', 'slug': 'banktransfer', 'icon': Asset.send, 'link': '/transfer', 'colour': successColour},
      {'title': 'Service Monitor', 'slug': 'service-monitoring', 'icon': Asset.activity, 'link': '/service-monitoring', 'colour': primaryColour},
      {'title': 'Network Monitor', 'slug': 'network-monitoring', 'icon': Asset.wifi, 'link': '/network-monitoring', 'colour': blueColour},
      // {'title': 'Betting', 'slug': 'airtime', 'icon': Asset.bet, 'link': '/betting', 'colour': errorColour[5]},
    ];
  }
}
