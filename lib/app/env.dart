import 'package:flutter/foundation.dart';

class ENV {
  static const String appName = "Cashbridge Business";
  // Debug-only: gates verbose HTTP logging (full request/response bodies + cURL), which on
  // the cashout path contains cleartext PAN, track2 and the PIN block. Tied to the build
  // mode so RELEASE builds on the 50k-device fleet never log cardholder data (PCI-DSS). Use
  // a debug build to get the verbose logs during development.
  static const bool appDebug = !kReleaseMode;
  static const String appKey = 'base64:2pexkzxCklubprwvff4NG4l/Qk6P6T2jOe88KzwyrjM=';

  static const baseUrl = 'https://api.cashbridgepay.com';

  // Device-facing POS API root on the cashbridgepay backend. A physical
  // terminal authenticates by hardware serial (no human JWT, no X-Business-ID);
  // the owning business is derived from the device token. See
  // backend/docs/pos_terminal_device_integration_milestones.md.
  static const deviceApi = '/v1/business/pos';

  static const device = "TRENDIT S680";
  static const channel = "POS";

  // Stable identifier for this POS app/device family. Sent on every request as
  // X-App-Key and on /app-update so the backend serves the right release set.
  // Other POS device apps set their own (e.g. 'pax-a920') — this is the only
  // device-specific value the OTA-update flow needs.
  static const posAppKey = "trendit-s680";

  // How long an operator's password login stays valid before the login gate is
  // shown again. The device itself stays authenticated to the backend
  // independently (device secret + silent token refresh), so a reboot no longer
  // forces the operator to re-enter their password — only an expired session or
  // an explicit logout does. Tune this to trade convenience against how often
  // the operator must re-prove the login password.
  static const operatorSessionTtl = Duration(days: 7);
}
