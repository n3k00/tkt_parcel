import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/services/backup_restore_service.dart';
import '../../../../core/services/app_info_service.dart';
import '../../../../core/services/storage_permission_service.dart';
import '../../../../core/services/voucher_print_speed.dart';
import '../../../../providers/parcel_repository_provider.dart';
import '../../../../shared/models/app_setup_config.dart';
import '../../../../shared/models/label_settings_config.dart';
import '../../../../shared/models/label_printer_selection.dart';

class SettingsViewData {
  const SettingsViewData({required this.appInfo});

  final AppVersionInfo appInfo;
}

class SettingsSetupNotifier extends AsyncNotifier<AppSetupConfig> {
  @override
  Future<AppSetupConfig> build() async {
    final repository = await ref.read(settingsRepositoryProvider.future);
    return repository.getAppSetup();
  }

  Future<void> saveSetup(AppSetupConfig config) async {
    state = const AsyncLoading();
    final repository = await ref.read(settingsRepositoryProvider.future);
    await repository.saveAppSetup(config);
    state = AsyncData(await repository.getAppSetup());
  }
}

class LabelSettingsNotifier extends AsyncNotifier<LabelSettingsConfig> {
  @override
  Future<LabelSettingsConfig> build() async {
    final repository = await ref.read(settingsRepositoryProvider.future);
    return repository.getLabelSettings();
  }

  Future<void> saveSettings(LabelSettingsConfig config) async {
    state = const AsyncLoading();
    final repository = await ref.read(settingsRepositoryProvider.future);
    await repository.saveLabelSettings(config);
    state = AsyncData(await repository.getLabelSettings());
  }

  Future<LabelSettingsConfig> loadProfile(LabelSizePreset labelSize) async {
    final repository = await ref.read(settingsRepositoryProvider.future);
    return repository.getLabelSettings(forSize: labelSize);
  }
}

final appInfoServiceProvider = Provider<AppInfoService>((ref) {
  return const AppInfoService();
});

final backupRestoreServiceProvider = Provider<BackupRestoreService>((ref) {
  return const BackupRestoreService();
});

final storagePermissionServiceProvider = Provider<StoragePermissionService>((
  ref,
) {
  return const StoragePermissionService();
});

final appVersionInfoProvider = FutureProvider<AppVersionInfo>((ref) async {
  final service = ref.watch(appInfoServiceProvider);
  return service.getAppVersionInfo();
});

final settingsSetupProvider =
    AsyncNotifierProvider<SettingsSetupNotifier, AppSetupConfig>(
      SettingsSetupNotifier.new,
    );

final labelSettingsProvider =
    AsyncNotifierProvider<LabelSettingsNotifier, LabelSettingsConfig>(
      LabelSettingsNotifier.new,
    );

final lastLabelPrinterProvider = FutureProvider<LabelPrinterSelection?>((
  ref,
) async {
  final repository = await ref.watch(settingsRepositoryProvider.future);
  return repository.getLastLabelPrinter();
});

Future<void> saveLastLabelPrinter(
  WidgetRef ref,
  LabelPrinterSelection printer,
) async {
  final repository = await ref.read(settingsRepositoryProvider.future);
  await repository.saveLastLabelPrinter(printer);
  ref.invalidate(lastLabelPrinterProvider);
}

final printerPresetProvider = FutureProvider<String>((ref) async {
  final repository = await ref.watch(settingsRepositoryProvider.future);
  return repository.getPrinterPreset();
});

final voucherPrintSpeedProvider = FutureProvider<VoucherPrintSpeed>((
  ref,
) async {
  final repository = await ref.watch(settingsRepositoryProvider.future);
  return repository.getVoucherPrintSpeed();
});

final settingsDataProvider = FutureProvider<SettingsViewData>((ref) async {
  final appInfo = await ref.watch(appVersionInfoProvider.future);

  return SettingsViewData(appInfo: appInfo);
});
