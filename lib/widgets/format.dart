/// 8900.0 → "8.900,00 ₺" (Türkçe para biçimi, ek paket olmadan)
String formatPrice(double value) {
  final fixed = value.toStringAsFixed(2);
  final parts = fixed.split('.');
  final whole = parts[0];
  final buffer = StringBuffer();
  for (var i = 0; i < whole.length; i++) {
    if (i > 0 && (whole.length - i) % 3 == 0) buffer.write('.');
    buffer.write(whole[i]);
  }
  return '$buffer,${parts[1]} ₺';
}

/// 0 → "01A", 11 → "12A": kontakt baskıdaki kare numarası
String frameLabel(int index) => '${(index + 1).toString().padLeft(2, '0')}A';
