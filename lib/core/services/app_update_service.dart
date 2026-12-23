import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:open_filex/open_filex.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppRelease {
  const AppRelease({
    required this.version,
    required this.buildNumber,
    required this.notes,
    required this.downloadUrl,
    required this.sha256Digest,
    required this.size,
  });

  final String version;
  final int buildNumber;
  final String notes;
  final Uri downloadUrl;
  final String sha256Digest;
  final int size;

  String get label => '$version ($buildNumber)';
}

class AppUpdateService {
  const AppUpdateService();

  static const releaseApi =
      'https://api.github.com/repos/n3k00/tkt-parcel-releases/releases/latest';
  static const productionPackage = 'com.theinkhathu.parcel';
  static const apkAssetName = 'tkt-parcel-prod.apk';
  static const _lastCheckKey = 'app_update_last_check_at';
  static const _maxApkBytes = 200 * 1024 * 1024;

  Future<bool> get isProductionApp async =>
      (await PackageInfo.fromPlatform()).packageName == productionPackage;

  Future<AppRelease?> checkForUpdate({bool automatic = false}) async {
    final installed = await PackageInfo.fromPlatform();
    if (installed.packageName != productionPackage) return null;

    if (automatic) {
      final preferences = await SharedPreferences.getInstance();
      final lastCheck = preferences.getInt(_lastCheckKey) ?? 0;
      final now = DateTime.now().millisecondsSinceEpoch;
      if (now - lastCheck < const Duration(days: 1).inMilliseconds) {
        return null;
      }
      await preferences.setInt(_lastCheckKey, now);
    }

    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 15);
    try {
      final request = await client.getUrl(Uri.parse(releaseApi));
      request.headers.set(
        HttpHeaders.acceptHeader,
        'application/vnd.github+json',
      );
      request.headers.set(HttpHeaders.userAgentHeader, 'TKT-Parcel-Android');
      final response = await request.close();
      if (response.statusCode == HttpStatus.notFound) return null;
      if (response.statusCode != HttpStatus.ok) {
        throw HttpException('Update check failed (${response.statusCode}).');
      }
      final body = await utf8.decoder.bind(response).join();
      final release = parseRelease(jsonDecode(body));
      final installedBuild = int.tryParse(installed.buildNumber);
      if (installedBuild == null) {
        throw const FormatException('Installed app build number is invalid.');
      }
      return release.buildNumber > installedBuild ? release : null;
    } finally {
      client.close(force: true);
    }
  }

  static AppRelease parseRelease(Object? data) {
    if (data is! Map<String, dynamic> || data['prerelease'] == true) {
      throw const FormatException('No stable Android release is available.');
    }
    final tag = data['tag_name'];
    final match = tag is String
        ? RegExp(r'^v(\d+\.\d+\.\d+)\+(\d+)$').firstMatch(tag)
        : null;
    if (match == null) {
      throw const FormatException('Invalid Android release version.');
    }
    final assets = data['assets'];
    if (assets is! List) {
      throw const FormatException('Android APK is missing from the release.');
    }
    Map<String, dynamic>? apk;
    for (final asset in assets) {
      if (asset is Map<String, dynamic> &&
          asset['name'] == apkAssetName &&
          asset['state'] == 'uploaded') {
        apk = asset;
        break;
      }
    }
    final uri = Uri.tryParse(apk?['browser_download_url'] as String? ?? '');
    final digest = apk?['digest'];
    final size = apk?['size'];
    if (uri == null ||
        uri.scheme != 'https' ||
        uri.host != 'github.com' ||
        !uri.path.startsWith('/n3k00/tkt-parcel-releases/releases/download/') ||
        digest is! String ||
        !RegExp(r'^sha256:[a-fA-F0-9]{64}$').hasMatch(digest) ||
        size is! int ||
        size <= 0 ||
        size > _maxApkBytes) {
      throw const FormatException('Android release asset is incomplete.');
    }
    return AppRelease(
      version: match.group(1)!,
      buildNumber: int.parse(match.group(2)!),
      notes: (data['body'] as String? ?? '').trim(),
      downloadUrl: uri,
      sha256Digest: digest.substring(7).toLowerCase(),
      size: size,
    );
  }

  Future<File> download(
    AppRelease release,
    void Function(double) onProgress,
  ) async {
    final directory = await getTemporaryDirectory();
    final file = File(
      '${directory.path}/tkt-parcel-update-${release.buildNumber}.apk',
    );
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 15);
    try {
      final request = await client.getUrl(release.downloadUrl);
      request.headers.set(HttpHeaders.userAgentHeader, 'TKT-Parcel-Android');
      final response = await request.close();
      if (response.statusCode != HttpStatus.ok) {
        throw HttpException('APK download failed (${response.statusCode}).');
      }
      final sink = file.openWrite();
      var received = 0;
      try {
        await for (final chunk in response.timeout(
          const Duration(seconds: 60),
        )) {
          received += chunk.length;
          if (received > _maxApkBytes || received > release.size) {
            throw const FormatException('APK download size is invalid.');
          }
          sink.add(chunk);
          onProgress(received / release.size);
        }
      } finally {
        await sink.close();
      }
      if (received != release.size) {
        throw const FormatException('APK download is incomplete.');
      }
      final digest = await sha256.bind(file.openRead()).first;
      if (digest.toString() != release.sha256Digest) {
        throw const FormatException('APK checksum does not match.');
      }
      return file;
    } catch (_) {
      if (await file.exists()) await file.delete();
      rethrow;
    } finally {
      client.close(force: true);
    }
  }

  Future<void> openInstaller(File apk) async {
    final result = await OpenFilex.open(
      apk.path,
      type: 'application/vnd.android.package-archive',
    );
    if (result.type != ResultType.done) {
      throw StateError(result.message);
    }
  }
}
