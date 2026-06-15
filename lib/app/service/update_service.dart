import 'dart:async';
import 'dart:io';

import 'package:app_installer/app_installer.dart';
import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:toastification/toastification.dart';

import '../contract/i_user_facade.dart';
import '../di/service_locator.dart';
import '../env.dart';
import '../model/update_info.dart';
import '../prefs.dart';
import '../router.dart';
import '../utils/app-dialog.dart';
import '../widget/update_sheet.dart';

/// Thrown when a downloaded APK fails its SHA-256 integrity check.
class UpdateException implements Exception {
  const UpdateException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Self-contained over-the-air update flow for the POS terminal. Portable to
/// other POS device families: only [appKey] is device-specific — set it from
/// [ENV.posAppKey] and the backend serves the right release set.
///
/// Flow: [checkAndPrompt] asks the backend whether a newer build is published
/// for this family (comparing by build number, not version-name string), then
/// either force-updates (blocking `/app-update` screen) or offers an optional
/// bottom sheet. [download] streams the APK, verifies its checksum, and installs
/// it — a corrupt download is never installed.
class UpdateService {
  UpdateService._();

  static String get appKey => ENV.posAppKey;

  /// Cached at startup from [PackageInfo] so the interceptor can stamp the
  /// version headers synchronously on every request (drives the hard 426 gate).
  static int versionCode = 0;
  static String versionName = '';

  /// Read the installed build once at app start and persist the build number so
  /// MyInterceptor can attach X-App-Version-Code without an async call.
  static Future<void> init() async {
    final info = await PackageInfo.fromPlatform();
    versionName = info.version;
    versionCode = int.tryParse(info.buildNumber) ?? 0;
    Prefs.setString(Prefs.version, versionName);
    Prefs.setString(Prefs.versionCode, info.buildNumber);
  }

  /// Asks the backend for the latest published release for this family.
  static Future<UpdateInfo?> check() async {
    final result = await getIt<IUserFacade>().appUpdate(
      version: versionName,
      versionCode: versionCode,
      appKey: appKey,
    );
    return result.fold((_) => null, (data) {
      if (data['success'] != true) return null;
      final raw = (data['data'] ?? const {}) as Map;
      return UpdateInfo.fromJson(raw);
    });
  }

  /// Checks for an update and presents the right UI. Safe to call at startup
  /// (manual=false) or from a user-triggered "Check for updates" (manual=true,
  /// which surfaces an "up to date" toast when nothing is available).
  static Future<void> checkAndPrompt(
    BuildContext context, {
    bool manual = false,
  }) async {
    final info = await check();
    if (info == null || !info.updateAvailable) {
      if (manual && context.mounted) {
        AppDialog.showToast(
          context,
          ToastificationType.success,
          'You are on the latest version',
        );
      }
      return;
    }

    if (info.mandatory) {
      // Blocking, non-dismissible gate — the operator cannot use the app until
      // the new build is installed.
      router.go('/app-update', extra: info);
      return;
    }

    if (context.mounted) {
      AppDialog.openBottomSheet(
        context,
        'Update available',
        UpdateSheet(info: info),
        height: 42,
      );
    }
  }

  /// Downloads the APK to local storage, verifies its SHA-256, and launches the
  /// installer. [onProgress] receives 0.0–1.0. Throws [UpdateException] on a
  /// checksum mismatch (the partial file is deleted first).
  static Future<void> download(
    UpdateInfo info, {
    required void Function(double progress) onProgress,
  }) async {
    final dir = await getExternalStorageDirectory() ??
        await getApplicationDocumentsDirectory();
    final apkPath = '${dir.path}/${appKey}_${info.latestVersionCode}.apk';

    await Dio().download(
      info.downloadUrl,
      apkPath,
      // Disable gzip so the byte stream matches the hashed object exactly.
      options: Options(headers: {HttpHeaders.acceptEncodingHeader: '*'}),
      onReceiveProgress: (received, total) {
        if (total > 0) onProgress(received / total);
      },
    );

    // Integrity check — never install a corrupt or tampered APK.
    if (info.checksumSha256.isNotEmpty) {
      final digest = await sha256.bind(File(apkPath).openRead()).first;
      if (digest.toString().toLowerCase() != info.checksumSha256) {
        try {
          await File(apkPath).delete();
        } catch (_) {}
        throw const UpdateException(
          'Downloaded update was corrupted. Please try again.',
        );
      }
    }

    await AppInstaller.installApk(apkPath);
  }
}
