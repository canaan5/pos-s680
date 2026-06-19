import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Service for securely storing and retrieving sensitive data like tokens.
/// Singleton — same instance everywhere in the business app.
class SecureStorageService {
  static final SecureStorageService _instance =
      SecureStorageService._internal();
  factory SecureStorageService() => _instance;
  SecureStorageService._internal();

  // resetOnError: true recovers from AEADBadTagException / corrupted Keystore
  // entries that occur after reinstall, cloud-restore, or lock-screen changes.
  static const _androidOptions = AndroidOptions(
    encryptedSharedPreferences: true,
    resetOnError: true,
  );

  final FlutterSecureStorage _storage = const FlutterSecureStorage(
    aOptions: _androidOptions,
  );

  /// Save a key-value pair
  Future<void> write(String key, String value) async {
    try {
      await _storage.write(key: key, value: value);
    } on PlatformException {
      await _recoverAndRetryWrite(key, value);
    }
  }

  /// Read a value by key
  Future<String?> read(String key) async {
    try {
      return await _storage.read(key: key);
    } on PlatformException {
      await _recoverStorage();
      return null;
    }
  }

  /// Delete a value by key
  Future<void> delete(String key) async {
    try {
      await _storage.delete(key: key);
    } on PlatformException {
      await _recoverStorage();
    }
  }

  /// Delete all stored values
  Future<void> deleteAll() async {
    try {
      await _storage.deleteAll();
    } on PlatformException {
      // Best-effort: clear via unencrypted path so at minimum we remove
      // metadata that would keep triggering the bad-tag error.
      await const FlutterSecureStorage(
        aOptions: AndroidOptions(encryptedSharedPreferences: false),
      ).deleteAll();
    }
  }

  /// Check if a key exists
  Future<bool> containsKey(String key) async {
    final value = await read(key);
    return value != null;
  }

  /// Get all stored keys
  Future<Map<String, String>> readAll() async {
    try {
      return await _storage.readAll();
    } on PlatformException {
      await _recoverStorage();
      return {};
    }
  }

  // Clears corrupted storage so the next init starts clean.
  Future<void> _recoverStorage() async {
    try {
      await const FlutterSecureStorage(
        aOptions: AndroidOptions(encryptedSharedPreferences: false),
      ).deleteAll();
    } catch (_) {
      // Nothing more we can do if even the fallback delete fails.
    }
  }

  Future<void> _recoverAndRetryWrite(String key, String value) async {
    await _recoverStorage();
    try {
      await _storage.write(key: key, value: value);
    } catch (_) {
      // Swallow: storage is unusable; the caller will see missing data on
      // next read and handle it (e.g. re-authenticate).
    }
  }
}
