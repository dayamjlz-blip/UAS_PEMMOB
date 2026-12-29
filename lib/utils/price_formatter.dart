class PriceFormatter {
  PriceFormatter._();

  static String formatRupiah(int amount, {String fallback = 'Hemat'}) {
    if (amount <= 0) return fallback;
    final digits = amount.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      final reverseIndex = digits.length - i;
      buffer.write(digits[i]);
      if (reverseIndex > 1 && reverseIndex % 3 == 1) {
        buffer.write('.');
      }
    }
    return 'Rp $buffer';
  }
}
