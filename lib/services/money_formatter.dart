/// Formats a number as a money string with thousands separators and
/// exactly two decimal places, e.g. 1250.5 -> "1,250.50".
String formatMoney(double value) {
  final isNegative = value < 0;
  final fixed = value.abs().toStringAsFixed(2);
  final parts = fixed.split('.');
  final wholePart = parts[0];
  final decimalPart = parts[1];

  final buffer = StringBuffer();
  for (var i = 0; i < wholePart.length; i++) {
    if (i > 0 && (wholePart.length - i) % 3 == 0) {
      buffer.write(',');
    }
    buffer.write(wholePart[i]);
  }

  return '${isNegative ? '-' : ''}${buffer.toString()}.$decimalPart';
}
