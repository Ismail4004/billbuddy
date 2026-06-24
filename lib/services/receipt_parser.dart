import '../models/bill_item.dart';

/// Turns raw OCR text from a receipt photo into a best-guess list of
/// [BillItem]s. OCR on real-world receipts is messy, so this is
/// deliberately forgiving — it's meant to get the user 70-80% of the
/// way there, with the expectation they'll review and fix results
/// on the next screen, not that it'll be perfect.
class ReceiptParser {
  /// Matches a trailing price at the end of a line, e.g. "1,250.00",
  /// "250.50", "99", with an optional currency symbol/code before it.
  static final RegExp _priceAtEnd = RegExp(
    r'(?:rs\.?|pkr|\$|usd|€|£)?\s*([0-9]{1,3}(?:[.,][0-9]{3})*(?:[.,][0-9]{1,2})?)\s*$',
    caseSensitive: false,
  );

  /// Lines that are clearly metadata, not purchasable items.
  static final RegExp _skipLine = RegExp(
    r'^(sub\s*-?total|total|tax|gst|vat|tip|service\s*charge|change|cash|'
    r'card|visa|mastercard|balance|due|paid|amount|qty|item|description|'
    r'thank you|welcome|receipt|invoice|date|time|cashier|table|order\s*#?|'
    r'phone|tel|address|www\.|http)',
    caseSensitive: false,
  );

  static double? _parsePrice(String raw) {
    var cleaned = raw.trim();
    // Normalize "1,250.00" and "1.250,00" style separators down to a
    // plain decimal with '.' before parsing.
    if (cleaned.contains(',') && cleaned.contains('.')) {
      cleaned = cleaned.replaceAll(',', '');
    } else if (cleaned.contains(',') && !cleaned.contains('.')) {
      // Ambiguous "1,250" (thousands) vs "12,50" (decimal) — assume
      // thousands separator if there are 3 digits after the comma.
      final parts = cleaned.split(',');
      if (parts.last.length == 3) {
        cleaned = cleaned.replaceAll(',', '');
      } else {
        cleaned = cleaned.replaceAll(',', '.');
      }
    }
    return double.tryParse(cleaned);
  }

  /// Parses raw OCR text into a list of guessed items.
  /// Lines that look like totals, tax, or other metadata are skipped
  /// so they don't get double-counted as purchasable items.
  static List<BillItem> parse(String ocrText) {
    final lines = ocrText
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();

    final items = <BillItem>[];

    for (final line in lines) {
      if (_skipLine.hasMatch(line)) continue;

      final match = _priceAtEnd.firstMatch(line);
      if (match == null) continue;

      final priceStr = match.group(1);
      if (priceStr == null) continue;

      final price = _parsePrice(priceStr);
      if (price == null || price <= 0) continue;

      // Whatever's left after stripping the price is the item name.
      var name = line.substring(0, match.start).trim();
      // Strip leading quantity markers like "2x" or "2 x".
      final qtyMatch = RegExp(r'^(\d+)\s*x\s*', caseSensitive: false)
          .firstMatch(name);
      var quantity = 1;
      if (qtyMatch != null) {
        quantity = int.tryParse(qtyMatch.group(1) ?? '1') ?? 1;
        name = name.substring(qtyMatch.end).trim();
      }
      // Strip stray leading bullet/dash/dot characters left by OCR noise.
      name = name.replaceFirst(RegExp(r'^[-•.*]+\s*'), '').trim();

      if (name.isEmpty) continue;

      items.add(BillItem(
        name: _titleCase(name),
        price: quantity > 1 ? price / quantity : price,
        quantity: quantity,
      ));
    }

    return items;
  }

  /// Best-effort guess at the receipt's tax and tip lines, if present.
  static ({double? tax, double? tip, double? total}) parseTotals(
      String ocrText) {
    double? tax;
    double? tip;
    double? total;

    for (final rawLine in ocrText.split('\n')) {
      final line = rawLine.trim();
      if (line.isEmpty) continue;

      final match = _priceAtEnd.firstMatch(line);
      if (match == null) continue;
      final priceStr = match.group(1);
      if (priceStr == null) continue;
      final value = _parsePrice(priceStr);
      if (value == null) continue;

      final lower = line.toLowerCase();
      if (tax == null && RegExp(r'\b(tax|gst|vat)\b').hasMatch(lower)) {
        tax = value;
      } else if (tip == null &&
          RegExp(r'\b(tip|service\s*charge|gratuity)\b').hasMatch(lower)) {
        tip = value;
      } else if (total == null &&
          RegExp(r'\b(grand\s*total|total\s*due|^total)\b')
              .hasMatch(lower) &&
          !lower.contains('subtotal')) {
        total = value;
      }
    }

    return (tax: tax, tip: tip, total: total);
  }

  static String _titleCase(String input) {
    if (input.isEmpty) return input;
    return input
        .split(' ')
        .map((w) => w.isEmpty
            ? w
            : '${w[0].toUpperCase()}${w.substring(1).toLowerCase()}')
        .join(' ');
  }
}
