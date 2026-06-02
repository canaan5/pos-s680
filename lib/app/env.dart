class ENV {
  static const String appName = "kashpay POS";
  static const bool appDebug = true;
  static const String appKey = 'base64:2pexkzxCklubprwvff4NG4l/Qk6P6T2jOe88KzwyrjM=';

  static const baseUrl = 'https://api.cashbridgepay.com';

  // Device-facing POS API root on the cashbridgepay backend. A physical
  // terminal authenticates by hardware serial (no human JWT, no X-Business-ID);
  // the owning business is derived from the device token. See
  // backend/docs/pos_terminal_device_integration_milestones.md.
  static const deviceApi = '/v1/business/pos';

  static const device = "TRENDIT S680";
  static const channel = "POS";

  static const autoUpdateCount = 5;
}
