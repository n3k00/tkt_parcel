import 'dart:math';
import '../../core/services/voucher_print_speed.dart';

import '../../core/constants/receipt_strings.dart';
import '../../shared/models/label_settings_config.dart';
import '../../shared/models/label_printer_selection.dart';
import '../../shared/models/app_setup_config.dart';
import '../local/preferences/app_preferences.dart';

class SettingsRepository {
  SettingsRepository(this._preferences);

  static const _deviceIdPrefix = 'device';
  static const Map<String, String> _branchIdsByCityCode = {
    'TGI': 'source_tgi',
    'LSO': 'source_lso',
    'TCL': 'source_tcl',
    'LLM': 'gate_llm',
    'KGT': 'gate_kgt',
  };

  static const _defaultCityCode = 'TGI';
  static const _defaultAccountCode = 'A1';
  static const _defaultBusinessName = ReceiptStrings.defaultBusinessName;
  static const _defaultBusinessSubtitle =
      ReceiptStrings.defaultBusinessSubtitle;
  static const _defaultBusinessAddress = ReceiptStrings.defaultBusinessAddress;
  static const _defaultBusinessPhone = ReceiptStrings.defaultBusinessPhone;
  static const _defaultBusinessNameFontSize = 60.0;
  static const _defaultBusinessSubtitleFontSize = 26.0;
  static const _defaultBusinessAddressFontSize = 22.0;
  static const _defaultBusinessPhoneFontSize = 20.0;
  static const _defaultReceiptLabelFontSize = 28.0;
  static const _defaultReceiptValueFontSize = 30.0;
  static const _defaultReceiptTermsFontSize = 18.0;
  static const _defaultReceiptPaddingTop = 20.0;
  static const _defaultReceiptPaddingLeft = 24.0;
  static const _defaultReceiptPaddingRight = 24.0;
  static const _defaultReceiptPaddingBottom = 40.0;
  static const _defaultFooterMessage = ReceiptStrings.defaultFooter;
  static const _defaultPrinterPreset = 'balanced';
  static const _defaultLabelTitleFontSize = 78.0;
  static const _defaultLabelSubtitleFontSize = 30.0;
  static const _defaultLabelBodyFontSize = 42.0;
  static const _defaultLabelPaddingTop = 28.0;
  static const _defaultLabelPaddingHorizontal = 28.0;
  static const _defaultLabelRowGap = 18.0;

  final AppPreferences _preferences;

  Future<String> getOrCreateDeviceId() async {
    final savedDeviceId = _preferences.getDeviceId();
    if (savedDeviceId != null && savedDeviceId.trim().isNotEmpty) {
      return savedDeviceId.trim();
    }

    final generated = _generateDeviceId();
    await _preferences.setDeviceId(generated);
    return generated;
  }

  String branchIdForCityCode(String cityCode) {
    final normalized = cityCode.trim().toUpperCase();
    return _branchIdsByCityCode[normalized] ??
        'source_${normalized.toLowerCase()}';
  }

  Future<AppSetupConfig> getAppSetup() async {
    final cityCode = _preferences.getCityCode() ?? _defaultCityCode;
    final accountCode = _preferences.getAccountCode() ?? _defaultAccountCode;

    return AppSetupConfig(
      cityCode: cityCode.toUpperCase(),
      accountCode: accountCode.toUpperCase(),
      businessName: _preferences.getBusinessName() ?? _defaultBusinessName,
      businessSubtitle:
          _preferences.getBusinessSubtitle() ?? _defaultBusinessSubtitle,
      businessAddress:
          _preferences.getBusinessAddress() ?? _defaultBusinessAddress,
      businessPhone: _preferences.getBusinessPhone() ?? _defaultBusinessPhone,
      businessNameFontSize:
          _preferences.getBusinessNameFontSize() ??
          _defaultBusinessNameFontSize,
      businessSubtitleFontSize:
          _preferences.getBusinessSubtitleFontSize() ??
          _defaultBusinessSubtitleFontSize,
      businessAddressFontSize:
          _preferences.getBusinessAddressFontSize() ??
          _defaultBusinessAddressFontSize,
      businessPhoneFontSize:
          _preferences.getBusinessPhoneFontSize() ??
          _defaultBusinessPhoneFontSize,
      receiptLabelFontSize:
          _preferences.getReceiptLabelFontSize() ??
          _defaultReceiptLabelFontSize,
      receiptValueFontSize:
          _preferences.getReceiptValueFontSize() ??
          _defaultReceiptValueFontSize,
      receiptTermsFontSize:
          _preferences.getReceiptTermsFontSize() ??
          _defaultReceiptTermsFontSize,
      receiptPaddingTop:
          _preferences.getReceiptPaddingTop() ?? _defaultReceiptPaddingTop,
      receiptPaddingLeft:
          _preferences.getReceiptPaddingLeft() ?? _defaultReceiptPaddingLeft,
      receiptPaddingRight:
          _preferences.getReceiptPaddingRight() ?? _defaultReceiptPaddingRight,
      receiptPaddingBottom:
          _preferences.getReceiptPaddingBottom() ??
          _defaultReceiptPaddingBottom,
      footerMessage: _preferences.getFooterMessage() ?? _defaultFooterMessage,
    );
  }

  Future<void> saveAppSetup(AppSetupConfig config) async {
    await _preferences.setCityCode(config.cityCode.toUpperCase());
    await _preferences.setAccountCode(config.accountCode.toUpperCase());
    await _preferences.setBusinessName(config.businessName.trim());
    await _preferences.setBusinessSubtitle(config.businessSubtitle.trim());
    await _preferences.setBusinessAddress(config.businessAddress.trim());
    await _preferences.setBusinessPhone(config.businessPhone.trim());
    await _preferences.setBusinessNameFontSize(config.businessNameFontSize);
    await _preferences.setBusinessSubtitleFontSize(
      config.businessSubtitleFontSize,
    );
    await _preferences.setBusinessAddressFontSize(
      config.businessAddressFontSize,
    );
    await _preferences.setBusinessPhoneFontSize(config.businessPhoneFontSize);
    await _preferences.setReceiptLabelFontSize(config.receiptLabelFontSize);
    await _preferences.setReceiptValueFontSize(config.receiptValueFontSize);
    await _preferences.setReceiptTermsFontSize(config.receiptTermsFontSize);
    await _preferences.setReceiptPaddingTop(config.receiptPaddingTop);
    await _preferences.setReceiptPaddingLeft(config.receiptPaddingLeft);
    await _preferences.setReceiptPaddingRight(config.receiptPaddingRight);
    await _preferences.setReceiptPaddingBottom(config.receiptPaddingBottom);
    await _preferences.setFooterMessage((config.footerMessage ?? '').trim());
  }

  Future<String> getPrinterPreset() async {
    final preset = _preferences.getPrinterPreset();
    if (preset == null || preset.trim().isEmpty) {
      return _defaultPrinterPreset;
    }
    return preset.trim().toLowerCase();
  }

  Future<void> savePrinterPreset(String preset) async {
    await _preferences.setPrinterPreset(preset.trim().toLowerCase());
  }

  VoucherPrintSpeed getVoucherPrintSpeed() {
    return VoucherPrintSpeed.fromId(_preferences.getVoucherPrintSpeed());
  }

  Future<void> saveVoucherPrintSpeed(VoucherPrintSpeed speed) async {
    await _preferences.setVoucherPrintSpeed(speed.name);
  }

  Future<LabelSettingsConfig> getLabelSettings({
    LabelSizePreset? forSize,
  }) async {
    final labelSize =
        forSize ?? LabelSizePreset.fromId(_preferences.getLabelSize());
    final defaultFieldLabelFontSize = labelSize.isPortraitShippingLabel
        ? 20.0
        : 42.0;
    return LabelSettingsConfig(
      labelSize: labelSize,
      titleFontSize: _normalizeLabelValue(
        _preferences.getLabelTitleFontSize(labelSizeId: labelSize.id),
        fallback: _defaultLabelTitleFontSize,
        min: labelSize.isPortraitShippingLabel ? 36 : 52,
        max: labelSize.isPortraitShippingLabel ? 72 : 110,
      ),
      subtitleFontSize: _normalizeLabelValue(
        _preferences.getLabelSubtitleFontSize(labelSizeId: labelSize.id),
        fallback: _defaultLabelSubtitleFontSize,
        min: labelSize.isPortraitShippingLabel ? 14 : 22,
        max: labelSize.isPortraitShippingLabel ? 28 : 52,
      ),
      bodyFontSize: _normalizeLabelValue(
        _preferences.getLabelBodyFontSize(labelSizeId: labelSize.id),
        fallback: _defaultLabelBodyFontSize,
        min: labelSize.isPortraitShippingLabel ? 20 : 30,
        max: labelSize.isPortraitShippingLabel ? 38 : 64,
      ),
      fieldLabelFontSize: _normalizeLabelValue(
        _preferences.getLabelFieldLabelFontSize(labelSizeId: labelSize.id),
        fallback: defaultFieldLabelFontSize,
        min: labelSize.isPortraitShippingLabel ? 16 : 22,
        max: labelSize.isPortraitShippingLabel ? 30 : 56,
      ),
      paddingTop: _normalizeLabelValue(
        _preferences.getLabelPaddingTop(labelSizeId: labelSize.id),
        fallback: _defaultLabelPaddingTop,
        min: 0,
        max: labelSize.id == LabelSizePreset.mm75x50.id ? 80 : 48,
      ),
      paddingHorizontal: _normalizeLabelValue(
        _preferences.getLabelPaddingHorizontal(labelSizeId: labelSize.id),
        fallback: _defaultLabelPaddingHorizontal,
        min: 0,
        max: labelSize.id == LabelSizePreset.mm75x50.id ? 80 : 48,
      ),
      rowGap: _normalizeLabelValue(
        _preferences.getLabelRowGap(labelSizeId: labelSize.id),
        fallback: _defaultLabelRowGap,
        min: 0,
        max: labelSize.isPortraitShippingLabel
            ? 12
            : labelSize.id == LabelSizePreset.mm80x60.id
            ? 48
            : 40,
      ),
    );
  }

  Future<void> saveLabelSettings(LabelSettingsConfig config) async {
    final labelSizeId = config.labelSize.id;
    await _preferences.setLabelSize(labelSizeId);
    await _preferences.setLabelTitleFontSize(
      labelSizeId: labelSizeId,
      value: config.titleFontSize,
    );
    await _preferences.setLabelSubtitleFontSize(
      labelSizeId: labelSizeId,
      value: config.subtitleFontSize,
    );
    await _preferences.setLabelBodyFontSize(
      labelSizeId: labelSizeId,
      value: config.bodyFontSize,
    );
    await _preferences.setLabelFieldLabelFontSize(
      labelSizeId: labelSizeId,
      value: config.fieldLabelFontSize,
    );
    await _preferences.setLabelPaddingTop(
      labelSizeId: labelSizeId,
      value: config.paddingTop,
    );
    await _preferences.setLabelPaddingHorizontal(
      labelSizeId: labelSizeId,
      value: config.paddingHorizontal,
    );
    await _preferences.setLabelRowGap(
      labelSizeId: labelSizeId,
      value: config.rowGap,
    );
  }

  Future<LabelPrinterSelection?> getLastLabelPrinter() async {
    final id = _preferences.getLastLabelPrinterId();
    final name = _preferences.getLastLabelPrinterName();
    if (id == null ||
        id.trim().isEmpty ||
        name == null ||
        name.trim().isEmpty) {
      return null;
    }
    return LabelPrinterSelection(id: id.trim(), name: name.trim());
  }

  Future<void> saveLastLabelPrinter(LabelPrinterSelection printer) async {
    await _preferences.setLastLabelPrinter(
      id: printer.id.trim(),
      name: printer.name.trim(),
    );
  }

  String _generateDeviceId() {
    final random = Random.secure();
    final timestamp = DateTime.now().millisecondsSinceEpoch.toRadixString(36);
    final entropy = List.generate(
      4,
      (_) => random.nextInt(0x10000).toRadixString(16).padLeft(4, '0'),
    ).join();
    return '${_deviceIdPrefix}_${timestamp}_$entropy';
  }

  double _normalizeLabelValue(
    double? value, {
    required double fallback,
    required double min,
    required double max,
  }) {
    return (value ?? fallback).clamp(min, max).toDouble();
  }
}
