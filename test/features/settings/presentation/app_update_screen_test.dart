import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tkt_parcel/core/services/app_update_service.dart';
import 'package:tkt_parcel/features/settings/presentation/screens/app_update_screen.dart';
import 'package:tkt_parcel/providers/app_update_provider.dart';

final _release = AppRelease(
  version: '1.0.23',
  buildNumber: 26,
  notes: 'Update notes',
  downloadUrl: Uri.parse(
    'https://github.com/n3k00/tkt-parcel-releases/releases/download/v1.0.23+26/tkt-parcel-prod.apk',
  ),
  sha256Digest: 'a' * 64,
  size: 100,
);

class _UpdateService extends AppUpdateService {
  int checks = 0;
  int downloads = 0;
  int installs = 0;

  @override
  Future<AppRelease?> checkForUpdate() async {
    checks++;
    return _release;
  }

  @override
  Future<File> download(
    AppRelease release,
    void Function(double) onProgress,
  ) async {
    expect(release, same(_release));
    downloads++;
    onProgress(1);
    return File('test-update.apk');
  }

  @override
  Future<void> openInstaller(File apk) async {
    installs++;
  }
}

void main() {
  testWidgets('manual update screen checks again without auto-installing', (
    tester,
  ) async {
    final service = _UpdateService();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appUpdateServiceProvider.overrideWithValue(service)],
        child: const MaterialApp(home: AppUpdateScreen()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Version 1.0.23 (26)'), findsOneWidget);
    expect(service.checks, 1);
    expect(service.downloads, 0);
    await tester.tap(find.text('Check Again'));
    await tester.pumpAndSettle();
    expect(service.checks, 2);
    expect(service.installs, 0);
  });

  testWidgets(
    'confirmed startup release downloads directly without checking again',
    (tester) async {
      final service = _UpdateService();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [appUpdateServiceProvider.overrideWithValue(service)],
          child: MaterialApp(home: AppUpdateScreen(initialRelease: _release)),
        ),
      );
      await tester.pumpAndSettle();
      expect(service.checks, 0);
      expect(service.downloads, 1);
      expect(service.installs, 1);
      expect(find.text('Version 1.0.23 (26)'), findsOneWidget);
    },
  );
}
