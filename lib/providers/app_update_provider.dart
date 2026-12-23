import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/services/app_update_service.dart';

final appUpdateServiceProvider = Provider<AppUpdateService>((ref) {
  return const AppUpdateService();
});

final appLaunchUpdateCheckProvider = Provider<Future<AppRelease?> Function()>((
  ref,
) {
  final service = ref.watch(appUpdateServiceProvider);
  var attempted = false;

  // The root ProviderScope lives for one app launch, not one Home route.
  return () async {
    if (attempted) return null;
    attempted = true;
    return service.checkForUpdate();
  };
});
