import 'package:flutter_test/flutter_test.dart';
import 'package:boutique_manager/models/sale.dart';

void main() {
  group('SaleItem', () {
    test('creates with required fields', () {
      final item = SaleItem(
        productId: 'p-1',
        productName: 'Rice',
        quantity: 2,
        unitPrice: 5000,
      );
      expect(item.productId, 'p-1');
      expect(item.productName, 'Rice');
      expect(item.quantity, 2);
      expect(item.unitPrice, 5000);
    });

    test('subtotal calculates unitPrice * quantity', () {
      final item = SaleItem(
        productId: 'p-1',
        productName: 'Rice',
        quantity: 3,
        unitPrice: 5000,
      );
      expect(item.subtotal, 15000);
    });

    test('subtotal with quantity 1', () {
      final item = SaleItem(
        productId: 'p-1',
        productName: 'Oil',
        quantity: 1,
        unitPrice: 2500,
      );
      expect(item.subtotal, 2500);
    });

    test('toMap serializes correctly', () {
      final item = SaleItem(
        productId: 'p-1',
        productName: 'Rice',
        quantity: 2,
        unitPrice: 5000,
      );
      final map = item.toMap();
      expect(map['productId'], 'p-1');
      expect(map['productName'], 'Rice');
      expect(map['quantity'], 2);
      expect(map['unitPrice'], 5000);
    });

    test('fromMap deserializes correctly', () {
      final map = {
        'productId': 'p-2',
        'productName': 'Oil',
        'quantity': 5,
        'unitPrice': 2500.0,
      };
      final item = SaleItem.fromMap(map);
      expect(item.productId, 'p-2');
      expect(item.productName, 'Oil');
      expect(item.quantity, 5);
      expect(item.unitPrice, 2500.0);
    });

    test('roundtrip toMap/fromMap preserves data', () {
      final original = SaleItem(
        productId: 'p-1',
        productName: 'Test',
        quantity: 10,
        unitPrice: 100.5,
      );
      final restored = SaleItem.fromMap(original.toMap());
      expect(restored.productId, original.productId);
      expect(restored.productName, original.productName);
      expect(restored.quantity, original.quantity);
      expect(restored.unitPrice, original.unitPrice);
    });
  });

  group('Sale', () {
    SaleItem makeItem({
      String productId = 'p-1',
      String name = 'Item',
      int qty = 1,
      double price = 1000,
    }) =>
        SaleItem(
          productId: productId,
          productName: name,
          quantity: qty,
          unitPrice: price,
        );

    test('creates with auto-generated id', () {
      final sale = Sale(items: [makeItem()]);
      expect(sale.id, isNotEmpty);
      expect(sale.items.length, 1);
      expect(sale.customerName, isNull);
    });

    test('creates with custom id', () {
      final sale = Sale(id: 'sale-1', items: [makeItem()]);
      expect(sale.id, 'sale-1');
    });

    test('creates with customerName', () {
      final sale = Sale(items: [makeItem()], customerName: 'John');
      expect(sale.customerName, 'John');
    });

    test('date defaults to now', () {
      final before = DateTime.now();
      final sale = Sale(items: [makeItem()]);
      final after = DateTime.now();
      expect(sale.date.isAfter(before.subtract(const Duration(seconds: 1))), true);
      expect(sale.date.isBefore(after.add(const Duration(seconds: 1))), true);
    });

    test('total sums all item subtotals', () {
      final sale = Sale(items: [
        makeItem(price: 1000, qty: 2),
        makeItem(price: 500, qty: 3),
      ]);
      expect(sale.total, 3500);
    });

    test('total with single item', () {
      final sale = Sale(items: [makeItem(price: 5000, qty: 1)]);
      expect(sale.total, 5000);
    });

    test('total with empty items is 0', () {
      final sale = Sale(items: []);
      expect(sale.total, 0.0);
    });

    test('totalItems sums quantities', () {
      final sale = Sale(items: [
        makeItem(qty: 2),
        makeItem(qty: 3),
        makeItem(qty: 1),
      ]);
      expect(sale.totalItems, 6);
    });

    test('totalItems with empty items is 0', () {
      final sale = Sale(items: []);
      expect(sale.totalItems, 0);
    });

    test('toMap serializes correctly', () {
      final date = DateTime(2024, 6, 1);
      final sale = Sale(
        id: 'sale-1',
        items: [makeItem()],
        date: date,
        customerName: 'Alice',
      );
      final map = sale.toMap();
      expect(map['id'], 'sale-1');
      expect(map['items'], isList);
      expect((map['items'] as List).length, 1);
      expect(map['date'], date.toIso8601String());
      expect(map['customerName'], 'Alice');
    });

    test('toMap with null customerName', () {
      final sale = Sale(items: [makeItem()]);
      final map = sale.toMap();
      expect(map['customerName'], isNull);
    });

    test('fromMap deserializes correctly', () {
      final map = {
        'id': 'sale-2',
        'items': [
          {
            'productId': 'p-1',
            'productName': 'Rice',
            'quantity': 2,
            'unitPrice': 5000,
          }
        ],
        'date': '2024-06-01T00:00:00.000',
        'customerName': 'Bob',
      };
      final sale = Sale.fromMap(map);
      expect(sale.id, 'sale-2');
      expect(sale.items.length, 1);
      expect(sale.items.first.productName, 'Rice');
      expect(sale.customerName, 'Bob');
    });

    test('fromMap with null customerName', () {
      final map = {
        'id': 'sale-3',
        'items': <Map<String, dynamic>>[],
        'date': '2024-06-01T00:00:00.000',
        'customerName': null,
      };
      final sale = Sale.fromMap(map);
      expect(sale.customerName, isNull);
    });

    test('equality based on id', () {
      final s1 = Sale(id: 'same', items: [makeItem()]);
      final s2 = Sale(id: 'same', items: [makeItem(), makeItem()]);
      final s3 = Sale(id: 'diff', items: [makeItem()]);
      expect(s1, s2);
      expect(s1, isNot(s3));
    });

    test('hashCode based on id', () {
      final s1 = Sale(id: 'same', items: []);
      final s2 = Sale(id: 'same', items: [makeItem()]);
      expect(s1.hashCode, s2.hashCode);
    });

    test('toString returns readable format', () {
      final sale = Sale(
        id: 'sale-1',
        items: [makeItem(price: 1000, qty: 2)],
      );
      expect(sale.toString(), contains('sale-1'));
      expect(sale.toString(), contains('2000'));
    });

    test('roundtrip toMap/fromMap preserves data', () {
      final original = Sale(
        items: [
          makeItem(productId: 'p-1', name: 'A', qty: 2, price: 100),
          makeItem(productId: 'p-2', name: 'B', qty: 1, price: 200),
        ],
        customerName: 'Test Customer',
      );
      final restored = Sale.fromMap(original.toMap());
      expect(restored.id, original.id);
      expect(restored.items.length, 2);
      expect(restored.total, original.total);
      expect(restored.customerName, original.customerName);
    });
  });
}
