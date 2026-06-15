/// Typed view of the backend `/v1/business/pos/app-update` response (the `data`
/// object). The device compares by [latestVersionCode] (the integer build
/// number), verifies [checksumSha256] after downloading, and force-updates when
/// [mandatory] is true.
class UpdateInfo {
  const UpdateInfo({
    required this.updateAvailable,
    required this.currentVersionCode,
    required this.latestVersionName,
    required this.latestVersionCode,
    required this.mandatory,
    required this.minSupportedVersionCode,
    required this.downloadUrl,
    required this.checksumSha256,
    required this.fileSizeBytes,
    required this.releaseNotes,
  });

  final bool updateAvailable;
  final int currentVersionCode;
  final String latestVersionName;
  final int latestVersionCode;
  final bool mandatory;
  final int minSupportedVersionCode;
  final String downloadUrl;
  final String checksumSha256;
  final int fileSizeBytes;
  final String releaseNotes;

  factory UpdateInfo.fromJson(Map data) {
    return UpdateInfo(
      updateAvailable: data['update_available'] == true,
      currentVersionCode: _int(data['current_version_code']),
      latestVersionName:
          (data['latest_version_name'] ?? data['version'] ?? '').toString(),
      latestVersionCode: _int(data['latest_version_code']),
      mandatory: data['mandatory'] == true,
      minSupportedVersionCode: _int(data['min_supported_version_code']),
      // `download_url` is the canonical field; `link` is the legacy alias.
      downloadUrl: (data['download_url'] ?? data['link'] ?? '').toString(),
      checksumSha256: (data['checksum_sha256'] ?? '').toString().toLowerCase(),
      fileSizeBytes: _int(data['file_size_bytes']),
      releaseNotes: (data['release_notes'] ?? '').toString(),
    );
  }

  static int _int(dynamic v) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    return int.tryParse('${v ?? ''}') ?? 0;
  }
}
