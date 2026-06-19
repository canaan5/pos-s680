import 'package:kashpay_pos/app/biz/core/models/location_data.dart';

/// POS stub for the business app's geolocator-backed LocationService.
///
/// The terminal build does not depend on `geolocator`/`geocoding`, and the
/// device VAS/transfer endpoints do not require a body geo-fix (the backend
/// reads optional X-Location-* headers instead, which the cashout path already
/// supplies natively). The ported VAS providers call [getCurrentLocation] and
/// treat a null result as "no fix" — so this returns null and is a no-op.
class LocationService {
  Future<LocationData?> getCurrentLocation() async => null;

  void start() {}
  void stop() {}
}
