import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/services/app_update_service.dart';
import '../../../../providers/app_update_provider.dart';
import '../../../../shared/widgets/app_scaffold.dart';

class AppUpdateScreen extends ConsumerStatefulWidget {
  const AppUpdateScreen({super.key, this.initialRelease});

  static const routeName = '/settings/app-update';
  final AppRelease? initialRelease;

  @override
  ConsumerState<AppUpdateScreen> createState() => _AppUpdateScreenState();
}

class _AppUpdateScreenState extends ConsumerState<AppUpdateScreen> {
  AppUpdateService get _updates => ref.read(appUpdateServiceProvider);
  AppRelease? _release;
  bool _checking = true;
  bool _downloading = false;
  double _progress = 0;
  String? _error;

  @override
  void initState() {
    super.initState();
    _release = widget.initialRelease;
    if (_release == null) {
      _check();
    } else {
      _checking = false;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _downloadAndInstall();
      });
    }
  }

  Future<void> _check() async {
    setState(() {
      _checking = true;
      _error = null;
    });
    try {
      final release = await _updates.checkForUpdate();
      if (!mounted) return;
      setState(() => _release = release);
    } on FormatException {
      if (!mounted) return;
      setState(
        () => _error =
            'Release အချက်အလက် မပြည့်စုံသေးပါ။ App တာဝန်ခံကို ဆက်သွယ်ပါ။',
      );
    } catch (_) {
      if (!mounted) return;
      setState(
        () => _error =
            'Update ကို စစ်လို့မရပါ။ Internet ချိတ်ဆက်မှုကို စစ်ပြီး ပြန်ကြိုးစားပါ။',
      );
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  Future<void> _downloadAndInstall() async {
    final release = _release;
    if (release == null || _downloading) return;
    setState(() {
      _downloading = true;
      _progress = 0;
      _error = null;
    });
    try {
      final apk = await _updates.download(release, (progress) {
        if (mounted && (progress * 100).floor() != (_progress * 100).floor()) {
          setState(() => _progress = progress);
        }
      });
      if (!mounted) return;
      await _updates.openInstaller(apk);
    } on FormatException {
      if (!mounted) return;
      setState(
        () => _error =
            'Download လုပ်ထားသော APK ကို အတည်မပြုနိုင်ပါ။ ပြန်စမ်းပါ၊ ဆက်ဖြစ်နေရင် app တာဝန်ခံကို ဆက်သွယ်ပါ။',
      );
    } catch (_) {
      if (!mounted) return;
      setState(
        () => _error =
            'Update ကို download/install မလုပ်နိုင်ပါ။ နေရာလွတ်နဲ့ Install unknown apps ခွင့်ပြုချက်ကို စစ်ပြီး ပြန်ကြိုးစားပါ။',
      );
    } finally {
      if (mounted) setState(() => _downloading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final release = _release;
    return AppScaffold(
      title: 'App Update',
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 540),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              if (_checking) ...[
                const LinearProgressIndicator(),
                const SizedBox(height: 12),
                const Text('Update စစ်နေသည်...'),
              ] else if (release == null && _error == null)
                const ListTile(
                  leading: Icon(Icons.check_circle_outline),
                  title: Text('App version အသစ်မရှိသေးပါ'),
                ),
              if (release != null) ...[
                Text(
                  'Version ${release.label}',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                if (release.notes.isNotEmpty) Text(release.notes),
                const SizedBox(height: 20),
                if (_downloading) ...[
                  LinearProgressIndicator(value: _progress),
                  const SizedBox(height: 8),
                  Text(
                    '${(_progress * 100).toStringAsFixed(0)}% download လုပ်နေသည်',
                  ),
                ] else
                  FilledButton.icon(
                    onPressed: _downloadAndInstall,
                    icon: const Icon(Icons.download_rounded),
                    label: const Text('Download & Install'),
                  ),
                const SizedBox(height: 8),
                const Text(
                  'Installation ကို Android မှာ အတည်ပြုရန် လိုပါသည်။ လုပ်လက်စ ဘောင်ချာကို အရင်ပြီးအောင်လုပ်ပါ။',
                ),
              ],
              if (_error != null) ...[
                Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
                const SizedBox(height: 12),
              ],
              if (!_checking && !_downloading)
                TextButton.icon(
                  onPressed: _check,
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Check Again'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
