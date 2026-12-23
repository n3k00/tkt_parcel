import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tkt_parcel/core/services/app_update_service.dart';
import 'package:tkt_parcel/providers/app_update_provider.dart';

class _TestUpdateService extends AppUpdateService {
  _TestUpdateService(this.result);

  final Future<AppRelease?> Function() result;
  int checks = 0;

  @override
  Future<AppRelease?> checkForUpdate() {
    checks++;
    return result();
  }
}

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

  test('checks on every new app scope, without a daily limit', () async {
    final available = AppUpdateService.parseRelease(release());
    final service = _TestUpdateService(() async => available);

    for (var launch = 0; launch < 2; launch++) {
      final container = ProviderContainer(
        overrides: [appUpdateServiceProvider.overrideWithValue(service)],
      );
      try {
        expect(
          await container.read(appLaunchUpdateCheckProvider)(),
          same(available),
        );
        expect(await container.read(appLaunchUpdateCheckProvider)(), isNull);
      } finally {
        container.dispose();
      }
    }
    expect(service.checks, 2);
  });

  test('concurrent Home checks do not start another request', () async {
    final result = Completer<AppRelease?>();
    final service = _TestUpdateService(() => result.future);
    final container = ProviderContainer(
      overrides: [appUpdateServiceProvider.overrideWithValue(service)],
    );
    addTearDown(container.dispose);

    final first = container.read(appLaunchUpdateCheckProvider)();
    expect(await container.read(appLaunchUpdateCheckProvider)(), isNull);
    result.complete(AppUpdateService.parseRelease(release()));
    expect(await first, isNotNull);
    expect(service.checks, 1);
  });

  test(
    'failed automatic check does not block manual checks or a new launch',
    () async {
      final available = AppUpdateService.parseRelease(release());
      var online = false;
      final service = _TestUpdateService(() async {
        if (!online) throw StateError('Offline');
        return available;
      });
      final first = ProviderContainer(
        overrides: [appUpdateServiceProvider.overrideWithValue(service)],
      );
      addTearDown(first.dispose);
      await expectLater(
        first.read(appLaunchUpdateCheckProvider)(),
        throwsStateError,
      );
      expect(await first.read(appLaunchUpdateCheckProvider)(), isNull);
      online = true;
      expect(
        await first.read(appUpdateServiceProvider).checkForUpdate(),
        same(available),
      );

      final reopened = ProviderContainer(
        overrides: [appUpdateServiceProvider.overrideWithValue(service)],
      );
      addTearDown(reopened.dispose);
      expect(
        await reopened.read(appLaunchUpdateCheckProvider)(),
        same(available),
      );
      expect(service.checks, 3);
    },
  );
}
