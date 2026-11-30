import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tkt_parcel/core/services/print_service.dart';
import 'package:tkt_parcel/core/services/voucher_print_speed.dart';
import 'package:tkt_parcel/data/local/preferences/app_preferences.dart';
import 'package:tkt_parcel/data/repositories/settings_repository.dart';

void main() {
  test('speed profile is device-local and defaults to stable', () async {
    SharedPreferences.setMockInitialValues({});
    final repository = SettingsRepository(await AppPreferences.create());
    expect(repository.getVoucherPrintSpeed(), VoucherPrintSpeed.stable);
    await repository.saveVoucherPrintSpeed(VoucherPrintSpeed.fast);
    expect(repository.getVoucherPrintSpeed(), VoucherPrintSpeed.fast);
    expect(VoucherPrintSpeed.fromId('unknown'), VoucherPrintSpeed.stable);
  });

  test(
    'voucher config uses selected speed without changing paper settings',
    () {
      const service = PrintService();
      final stable = service.defaultVoucherConfig();
      final balanced = service.defaultVoucherConfig(
        speed: VoucherPrintSpeed.balanced,
      );
      final fast = service.defaultVoucherConfig(speed: VoucherPrintSpeed.fast);
      expect((stable.maxChunkSize, stable.chunkDelayMs), (180, 12));
      expect((balanced.maxChunkSize, balanced.chunkDelayMs), (512, 6));
      expect((fast.maxChunkSize, fast.chunkDelayMs), (1024, 4));
      expect(fast.width, stable.width);
      expect(fast.feedLinesAfterPrint, stable.feedLinesAfterPrint);
    },
  );
}
