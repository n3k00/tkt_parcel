class LabelSizePreset {
  const LabelSizePreset({
    required this.id,
    required this.label,
    required this.widthMm,
    required this.heightMm,
    required this.widthPx,
    required this.heightPx,
  });

  static const mm75x50 = LabelSizePreset(
    id: '75x50',
    label: '75 x 50 mm',
    widthMm: 75,
    heightMm: 50,
    widthPx: 600,
    heightPx: 400,
  );

  static const mm80x60 = LabelSizePreset(
    id: '80x60',
    label: '80 x 60 mm',
    widthMm: 80,
    heightMm: 60,
    widthPx: 640,
    heightPx: 480,
  );

  static const mm75x90 = LabelSizePreset(
    id: '75x90',
    label: '75 x 90 mm',
    widthMm: 75,
    heightMm: 90,
    widthPx: 600,
    heightPx: 720,
  );

  static const mm75x100 = LabelSizePreset(
    id: '75x100',
    label: '75 x 100 mm',
    widthMm: 75,
    heightMm: 100,
    widthPx: 600,
    heightPx: 800,
  );

  static const values = [mm75x50, mm80x60, mm75x90, mm75x100];

  final String id;
  final String label;
  final double widthMm;
  final double heightMm;
  final int widthPx;
  final int heightPx;

  bool get isPortraitShippingLabel => id == mm75x90.id || id == mm75x100.id;

  double get aspectRatio => widthMm / heightMm;

  static LabelSizePreset fromId(String? id) {
    final normalized = id?.trim().toLowerCase();
    for (final preset in values) {
      if (preset.id == normalized) {
        return preset;
      }
    }
    return mm75x50;
  }
}

class LabelSettingsConfig {
  const LabelSettingsConfig({
    required this.labelSize,
    required this.titleFontSize,
    required this.subtitleFontSize,
    required this.bodyFontSize,
    this.fieldLabelFontSize = 0,
    required this.paddingTop,
    required this.paddingHorizontal,
    required this.rowGap,
  });

  final LabelSizePreset labelSize;
  final double titleFontSize;
  final double subtitleFontSize;
  final double bodyFontSize;
  final double fieldLabelFontSize;
  final double paddingTop;
  final double paddingHorizontal;
  final double rowGap;

  LabelSettingsConfig copyWith({
    LabelSizePreset? labelSize,
    double? titleFontSize,
    double? subtitleFontSize,
    double? bodyFontSize,
    double? fieldLabelFontSize,
    double? paddingTop,
    double? paddingHorizontal,
    double? rowGap,
  }) {
    return LabelSettingsConfig(
      labelSize: labelSize ?? this.labelSize,
      titleFontSize: titleFontSize ?? this.titleFontSize,
      subtitleFontSize: subtitleFontSize ?? this.subtitleFontSize,
      bodyFontSize: bodyFontSize ?? this.bodyFontSize,
      fieldLabelFontSize: fieldLabelFontSize ?? this.fieldLabelFontSize,
      paddingTop: paddingTop ?? this.paddingTop,
      paddingHorizontal: paddingHorizontal ?? this.paddingHorizontal,
      rowGap: rowGap ?? this.rowGap,
    );
  }
}
