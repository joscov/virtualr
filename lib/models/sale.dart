import 'package:uuid/uuid.dart';

const _uuid = Uuid();

class SaleItem {
  final String productId;
  final String productName;
  final int quantity;
  final double unitPrice;

  const SaleItem({
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.unitPrice,
  });

  double get subtotal => unitPrice * quantity;

  Map<String, dynamic> toMap() {
    return {
      'productId': productId,
      'productName': productName,
      'quantity': quantity,
      'unitPrice': unitPrice,
    };
  }

  factory SaleItem.fromMap(Map<String, dynamic> map) {
    return SaleItem(
      productId: map['productId'] as String,
      productName: map['productName'] as String,
      quantity: map['quantity'] as int,
      unitPrice: (map['unitPrice'] as num).toDouble(),
    );
  }
}

class Sale {
  final String id;
  final List<SaleItem> items;
  final DateTime date;
  final String? customerName;

  Sale({
    String? id,
    required this.items,
    DateTime? date,
    this.customerName,
  })  : id = id ?? _uuid.v4(),
        date = date ?? DateTime.now();

  double get total => items.fold(0.0, (sum, item) => sum + item.subtotal);

  int get totalItems => items.fold(0, (sum, item) => sum + item.quantity);

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'items': items.map((i) => i.toMap()).toList(),
      'date': date.toIso8601String(),
      'customerName': customerName,
    };
  }

  factory Sale.fromMap(Map<String, dynamic> map) {
    return Sale(
      id: map['id'] as String,
      items: (map['items'] as List)
          .map((i) => SaleItem.fromMap(i as Map<String, dynamic>))
          .toList(),
      date: DateTime.parse(map['date'] as String),
      customerName: map['customerName'] as String?,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is Sale && id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'Sale(id: $id, total: $total, items: ${items.length})';
}
