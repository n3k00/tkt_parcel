import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/layout/app_responsive.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../providers/app_update_provider.dart';
import '../../../../providers/parcel_repository_provider.dart';
import '../../../../providers/printer_provider.dart';
import '../../../../shared/helpers/printer_connect_navigation.dart';
import '../../../../shared/widgets/app_drawer.dart';
import '../../../../shared/widgets/app_scaffold.dart';
import '../../../settings/presentation/screens/app_update_screen.dart';
import '../widgets/parcel_form_view.dart';
import '../widgets/parcel_next_action_button.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  static const routeName = '/home';

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(_checkForUpdate());
      unawaited(
        ref
            .read(syncRepositoryProvider.future)
            .then((repository) => repository.pullParcelsFromServer())
            .catchError((_) {
              return 0;
            }),
      );
    });
  }

  Future<void> _checkForUpdate() async {
    try {
      final release = await ref.read(appLaunchUpdateCheckProvider)();
      if (!mounted ||
          release == null ||
          ModalRoute.of(context)?.isCurrent != true) {
        return;
      }
      final openUpdate = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('App Update ရရှိနေပါပြီ'),
          content: Text(
            'Version ${release.label} ကို download လုပ်နိုင်ပါပြီ။',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Later'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Update Now'),
            ),
          ],
        ),
      );
      if (mounted && openUpdate == true) {
        await Navigator.of(
          context,
        ).pushNamed(AppUpdateScreen.routeName, arguments: release);
      }
    } catch (_) {
      // Update checks must not interrupt voucher creation when offline.
    }
  }

  @override
  Widget build(BuildContext context) {
    final printerState = ref.watch(printerStateProvider);
    final printerConnected = printerState.isConnected;
    final printerBusy = printerState.isBusy || printerState.isScanning;
    final theme = Theme.of(context);

    return AppScaffold(
      title: 'Create Parcel Voucher',
      drawer: const AppDrawer(currentRoute: HomeScreen.routeName),
      actions: [
        IconButton(
          key: const Key('home-printer-action'),
          tooltip: 'Printers',
          onPressed: () {
            openPrinterConnectPage(context, ref);
          },
          icon: Icon(
            printerConnected
                ? Icons.bluetooth_connected
                : Icons.bluetooth_disabled,
            color: printerConnected
                ? Colors.green
                : printerBusy
                ? Colors.amber.shade700
                : theme.colorScheme.outline,
          ),
        ),
      ],
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: const ParcelNextActionButton(),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final contentWidth = constraints.maxWidth >= AppBreakpoints.medium
              ? AppResponsive.centeredContentWidth(
                  context,
                  horizontalPadding: AppSpacing.lg,
                )
              : constraints.maxWidth;

          return Align(
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: contentWidth,
              child: ListView(
                padding: AppSpacing.screenPadding,
                children: const [ParcelFormView()],
              ),
            ),
          );
        },
      ),
    );
  }
}
