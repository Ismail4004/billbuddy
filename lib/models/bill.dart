import 'package:uuid/uuid.dart';
import 'bill_item.dart';
import 'person.dart';

const _uuid = Uuid();

enum SplitMode { even, itemized }

enum TaxTipMode { proportional, even }

/// The whole bill: who's involved, what was ordered, and how it's split.
class Bill {
  final String id;
  String title;
  DateTime date;
  List<Person> people;
  List<BillItem> items;
  double tax;
  double tip;
  SplitMode splitMode;
  TaxTipMode taxTipMode;
  String? receiptImagePath;

  Bill({
    String? id,
    this.title = 'Untitled bill',
    DateTime? date,
    List<Person>? people,
    List<BillItem>? items,
    this.tax = 0,
    this.tip = 0,
    this.splitMode = SplitMode.itemized,
    this.taxTipMode = TaxTipMode.proportional,
    this.receiptImagePath,
  })  : id = id ?? _uuid.v4(),
        date = date ?? DateTime.now(),
        people = people ?? [],
        items = items ?? [];

  double get subtotal => items.fold(0, (sum, item) => sum + item.total);

  double get grandTotal => subtotal + tax + tip;

  /// Even split: everyone pays an equal share of the grand total.
  double get evenShare =>
      people.isEmpty ? 0 : grandTotal / people.length;

  /// Itemized split: what a specific person owes, including their
  /// share of tax/tip (proportional or even, per [taxTipMode]).
  double amountOwedBy(String personId) {
    if (people.isEmpty) return 0;

    if (splitMode == SplitMode.even) {
      return evenShare;
    }

    final itemTotal =
        items.fold(0.0, (sum, item) => sum + item.shareFor(personId));

    final taxAndTip = tax + tip;
    if (taxAndTip == 0) return itemTotal;

    if (taxTipMode == TaxTipMode.even) {
      return itemTotal + (taxAndTip / people.length);
    }

    // Proportional: share of tax/tip matches this person's share of subtotal.
    if (subtotal == 0) return itemTotal + (taxAndTip / people.length);
    final proportion = itemTotal / subtotal;
    return itemTotal + (taxAndTip * proportion);
  }

  /// Items that haven't been assigned to anyone yet.
  List<BillItem> get unassignedItems =>
      items.where((i) => i.assignedTo.isEmpty).toList();

  /// Sanity check: do all the per-person shares add up to the grand total?
  double get sumOfShares =>
      people.fold(0.0, (sum, p) => sum + amountOwedBy(p.id));

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'date': date.toIso8601String(),
        'people': people.map((p) => p.toJson()).toList(),
        'items': items.map((i) => i.toJson()).toList(),
        'tax': tax,
        'tip': tip,
        'splitMode': splitMode.name,
        'taxTipMode': taxTipMode.name,
        'receiptImagePath': receiptImagePath,
      };

  factory Bill.fromJson(Map<String, dynamic> json) => Bill(
        id: json['id'] as String,
        title: json['title'] as String,
        date: DateTime.parse(json['date'] as String),
        people: (json['people'] as List)
            .map((p) => Person.fromJson(p as Map<String, dynamic>))
            .toList(),
        items: (json['items'] as List)
            .map((i) => BillItem.fromJson(i as Map<String, dynamic>))
            .toList(),
        tax: (json['tax'] as num).toDouble(),
        tip: (json['tip'] as num).toDouble(),
        splitMode: SplitMode.values.firstWhere(
            (m) => m.name == json['splitMode'],
            orElse: () => SplitMode.itemized),
        taxTipMode: TaxTipMode.values.firstWhere(
            (m) => m.name == json['taxTipMode'],
            orElse: () => TaxTipMode.proportional),
        receiptImagePath: json['receiptImagePath'] as String?,
      );
}
