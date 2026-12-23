import 'package:flutter_test/flutter_test.dart';
import 'package:tkt_parcel/core/services/app_update_service.dart';

void main() {
  Map<String, Object?> release({
    String tag = 'v1.0.21+24',
    String assetName = AppUpdateService.apkAssetName,
    String? digest,
  }) => {
    'tag_name': tag,
    'body': 'Optional update',
    'prerelease': false,
    'assets': [
      {
        'name': assetName,
        'state': 'uploaded',
        'browser_download_url':
            'https://github.com/n3k00/tkt-parcel-releases/releases/download/$tag/$assetName',
        'digest': digest ?? 'sha256:${'a' * 64}',
        'size': 60000000,
      },
    ],
  };

  test('parses a stable Android production release', () {
    final parsed = AppUpdateService.parseRelease(release());
    expect(parsed.version, '1.0.21');
    expect(parsed.buildNumber, 24);
    expect(parsed.notes, 'Optional update');
    expect(parsed.sha256Digest, 'a' * 64);
  });

  test('rejects invalid tag and asset', () {
    expect(
      () => AppUpdateService.parseRelease(release(tag: 'v1.0.21')),
      throwsFormatException,
    );
    expect(
      () => AppUpdateService.parseRelease(release(assetName: 'app-dev.apk')),
      throwsFormatException,
    );
    expect(
      () => AppUpdateService.parseRelease(release(digest: '')),
      throwsFormatException,
    );
  });

  test('rejects prereleases', () {
    final data = release()..['prerelease'] = true;
    expect(() => AppUpdateService.parseRelease(data), throwsFormatException);
  });
}
