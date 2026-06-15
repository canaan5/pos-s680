import 'package:shared_preferences/shared_preferences.dart';

class Prefs {
  static const String theme = "theme";
  static const String accessToken = "app_token";
  // Device-auth credentials (cashbridgepay device API). Stored in secure
  // storage: the device secret is the long-lived terminal credential issued at
  // activation; the refresh token mints fresh access tokens.
  static const String deviceSecret = "device_secret";
  static const String refreshToken = "refresh_token";
  static const String activated = "activated";
  static const String firstTime = "first_time";
  static const String phone = "phone";
  static const String serial = "serial";
  static const String biometryEnabled = "bio_enabled";
  static const String pin = "pin";
  static const String password = "password";
  // Epoch-millis of the operator's last successful login. Drives the
  // operator-session window so the login gate isn't shown on every boot.
  static const String loginAt = "login_at";
  static const String deviceId = "deviceId";
  static const String version = "version";
  // Installed build number (pubspec '+N'). Stamped on every request as
  // X-App-Version-Code so the backend can hard-block (426) below-floor builds.
  static const String versionCode = "version_code";

  static SharedPreferences? _prefs;
  static Map<String, dynamic> memoryPrefs = <String, dynamic>{};

  static Future<SharedPreferences> load() async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!;
  }

  static void setString(String key, String value) {
    _prefs!.setString(key, value);
    memoryPrefs[key] = value;
  }

  static void setInt(String key, int value) {
    _prefs!.setInt(key, value);
    memoryPrefs[key] = value;
  }

  static void setDouble(String key, double value) {
    _prefs!.setDouble(key, value);
    memoryPrefs[key] = value;
  }

  static void setBool(String key, bool value) {
    _prefs!.setBool(key, value);
    memoryPrefs[key] = value;
  }

  static String? getString(String key, {String? def}) {
    String? val;
    if (memoryPrefs.containsKey(key)) {
      val = memoryPrefs[key];
    }
    val ??= _prefs!.getString(key);
    val ??= def;
    memoryPrefs[key] = val;
    return val;
  }

  static int? getInt(String key, {int? def}) {
    int? val;
    if (memoryPrefs.containsKey(key)) {
      val = memoryPrefs[key];
    }
    val ??= _prefs!.getInt(key);
    val ??= def;
    memoryPrefs[key] = val;
    return val;
  }

  static double? getDouble(String key, {double? def}) {
    double? val;
    if (memoryPrefs.containsKey(key)) {
      val = memoryPrefs[key];
    }
    val ??= _prefs!.getDouble(key);
    val ??= def;
    memoryPrefs[key] = val;
    return val;
  }

  static bool getBool(String key, {bool def = false}) {
    bool? val;
    if (memoryPrefs.containsKey(key)) {
      val = memoryPrefs[key];
    }
    val ??= _prefs!.getBool(key);
    val ??= def;
    memoryPrefs[key] = val;
    return val;
  }

  static Future<void> clear() {
    memoryPrefs.clear();
    return _prefs!.clear();
  }

  // Save the set
  static Future<void> saveSet(String key, Set<int> set) async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setStringList(key, set.map((e) => e.toString()).toList());
  }

  // Load the set
  static Future<Set<int>> loadSet(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(key) ?? [];
    return list.map(int.parse).toSet();
  }

  //Clear Set
  static Future<void> clearSet(String key) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(key);
  }
}
