enum VoucherPrintSpeed {
  stable('Stable', 180, 12),
  balanced('Balanced', 512, 6),
  fast('Fast', 1024, 4);

  const VoucherPrintSpeed(this.label, this.chunkSize, this.delayMs);

  final String label;
  final int chunkSize;
  final int delayMs;

  static VoucherPrintSpeed fromId(String? id) {
    for (final speed in values) {
      if (speed.name == id) return speed;
    }
    return stable;
  }
}
