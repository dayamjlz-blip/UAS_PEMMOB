/// Memformat angka Rupiah (mis. 8000) menjadi "Rp8.000" tanpa package intl.
String formatRupiah(int amount, {String fallback = 'Harga belum tersedia'}) {
  if (amount <= 0) return fallback;

  final digits = amount.toString();
  final buffer = StringBuffer();

  for (var i = 0; i < digits.length; i++) {
    final posFromRight = digits.length - i;
    buffer.write(digits[i]);
    if (posFromRight > 1 && posFromRight % 3 == 1) {
      buffer.write('.');
    }
  }
  return 'Rp$buffer';
}