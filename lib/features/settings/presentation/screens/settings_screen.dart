import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/services/app_update_service.dart';
import '../../../../core/layout/app_responsive.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_drawer.dart';
import '../../../../shared/widgets/app_error_view.dart';
import '../../../../shared/widgets/app_loading.dart';
import '../../../../shared/widgets/app_scaffold.dart';
import '../../../auth/presentation/screens/account_screen.dart';
import '../../../parcel/presentation/screens/home_screen.dart';
import '../../../printer/presentation/screens/printer_settings_screen.dart';
import '../providers/settings_provider.dart';
import 'label_settings_screen.dart';
import 'receipt_settings_screen.dart';
import 'backup_restore_screen.dart';
import 'diagnostic_logs_screen.dart';
import 'app_update_screen.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  static const routeName = '/settings';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsData = ref.watch(settingsDataProvider);

    return AppScaffold(
      title: AppStrings.settingsTitle,
      drawer: const AppDrawer(currentRoute: SettingsScreen.routeName),
      canPop: false,
      onBackNavigation: () {
        Navigator.of(context).pushReplacementNamed(HomeScreen.routeName);
      },
      leading: Builder(
        builder: (context) => IconButton(
          icon: const Icon(Icons.menu_rounded),
          onPressed: () {
            Scaffold.of(context).openDrawer();
          },
        ),
      ),
      body: settingsData.when(
        data: (data) {
          final appInfo = data.appInfo;

          return Align(
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: AppResponsive.centeredContentWidth(
                context,
                horizontalPadding: AppSpacing.md,
              ),
              child: ListView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.md,
                ),
                children: [
                  _SettingsListTile(
                    icon: Icons.account_circle_outlined,
                    title: 'Account',
                    subtitle: 'View branch access and sign out.',
                    onTap: () {
                      Navigator.of(context).pushNamed(AccountScreen.routeName);
                    },
                  ),
                  const Divider(height: 1, indent: AppSpacing.xl),
                  _SettingsListTile(
                    icon: Icons.receipt_long_outlined,
                    title: AppStrings.receiptSettingsTitle,
                    subtitle: AppStrings.receiptSettingsSubtitle,
                    onTap: () {
                      Navigator.of(
                        context,
                      ).pushNamed(ReceiptSettingsScreen.routeName);
                    },
                  ),
                  const Divider(height: 1, indent: AppSpacing.xl),
                  _SettingsListTile(
                    icon: Icons.label_outline_rounded,
                    title: AppStrings.labelSettingsTitle,
                    subtitle: AppStrings.labelSettingsSubtitle,
                    onTap: () {
                      Navigator.of(
                        context,
                      ).pushNamed(LabelSettingsScreen.routeName);
                    },
                  ),
                  const Divider(height: 1, indent: AppSpacing.xl),
                  _SettingsListTile(
                    icon: Icons.print_outlined,
                    title: AppStrings.printerSettingsTitle,
                    subtitle: AppStrings.printerSettingsSubtitle,
                    onTap: () {
                      Navigator.of(
                        context,
                      ).pushNamed(PrinterSettingsScreen.routeName);
                    },
                  ),
                  const Divider(height: 1, indent: AppSpacing.xl),
                  _SettingsListTile(
                    icon: Icons.backup_outlined,
                    title: AppStrings.backupRestoreTitle,
                    subtitle: AppStrings.backupRestoreSubtitle,
                    onTap: () {
                      Navigator.of(
                        context,
                      ).pushNamed(BackupRestoreScreen.routeName);
                    },
                  ),
                  const Divider(height: 1, indent: AppSpacing.xl),
                  _SettingsListTile(
                    icon: Icons.monitor_heart_outlined,
                    title: 'Diagnostic Logs',
                    subtitle: 'View printer, server, and sync errors.',
                    onTap: () {
                      Navigator.of(
                        context,
                      ).pushNamed(DiagnosticLogsScreen.routeName);
                    },
                  ),
                  const Divider(height: 1, indent: AppSpacing.xl),
                  if (appInfo.packageName ==
                      AppUpdateService.productionPackage) ...[
                    _SettingsListTile(
                      icon: Icons.system_update_rounded,
                      title: 'App Update',
                      subtitle: 'Check for a new Android version.',
                      onTap: () => Navigator.of(
                        context,
                      ).pushNamed(AppUpdateScreen.routeName),
                    ),
                    const Divider(height: 1, indent: AppSpacing.xl),
                  ],
                  _SettingsInfoTile(
                    icon: Icons.info_outline,
                    title: AppStrings.appVersionTitle,
                    subtitle:
                        '${appInfo.appName}\n${appInfo.versionLabel}\n${appInfo.packageName}',
                  ),
                ],
              ),
            ),
          );
        },
        loading: AppLoading.new,
        error: (error, _) => AppErrorView(message: error.toString()),
      ),
    );
  }
}

class _SettingsListTile extends StatelessWidget {
  const _SettingsListTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: 2,
      ),
      minLeadingWidth: 28,
      horizontalTitleGap: AppSpacing.sm,
      leading: Icon(icon),
      title: Text(title, style: AppTextStyles.label),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Text(subtitle, style: AppTextStyles.bodyMuted),
      ),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: onTap,
    );
  }
}

class _SettingsInfoTile extends StatelessWidget {
  const _SettingsInfoTile({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: 2,
      ),
      minLeadingWidth: 28,
      horizontalTitleGap: AppSpacing.sm,
      leading: Icon(icon),
      title: Text(title, style: AppTextStyles.label),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Text(subtitle, style: AppTextStyles.bodyMuted),
      ),
    );
  }
}
