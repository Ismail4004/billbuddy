import 'package:uuid/uuid.dart';

const _uuid = Uuid();

/// A single line item on the bill (e.g. "Chicken Biryani — 850.00").
/// `assignedTo` holds the ids of the people sharing this item.
/// An empty list means the item hasn't been assigned yet.
class BillItem {
  final String id;
  String name;
  double price;
  int quantity;
  List<String> assignedTo;

  BillItem({
    String? id,
    required this.name,
    required this.price,
    this.quantity = 1,
    List<String>? assignedTo,
  })  : id = id ?? _uuid.v4(),
        assignedTo = assignedTo ?? [];

  double get total => price * quantity;

  /// Share of this item's cost for a single assignee, split evenly
  /// among everyone this item is assigned to.
  double shareFor(String personId) {
    if (!assignedTo.contains(personId) || assignedTo.isEmpty) return 0;
    return total / assignedTo.length;
  }

  BillItem copyWith({
    String? name,
    double? price,
    int? quantity,
    List<String>? assignedTo,
  }) {
    return BillItem(
      id: id,
      name: name ?? this.name,
      price: price ?? this.price,
      quantity: quantity ?? this.quantity,
      assignedTo: assignedTo ?? List<String>.from(this.assignedTo),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'price': price,
        'quantity': quantity,
        'assignedTo': assignedTo,
      };

  factory BillItem.fromJson(Map<String, dynamic> json) => BillItem(
        id: json['id'] as String,
        name: json['name'] as String,
        price: (json['price'] as num).toDouble(),
        quantity: json['quantity'] as int? ?? 1,
        assignedTo: (json['assignedTo'] as List?)?.cast<String>() ?? [],
      );
}
