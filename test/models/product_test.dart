import 'package:flutter_test/flutter_test.dart';
import 'package:boutique_manager/models/product.dart';

void main() {
  group('Product', () {
    test('creates with auto-generated id', () {
      final p = Product(name: 'Rice', price: 5000, categoryId: 'cat-1');
      expect(p.id, isNotEmpty);
      expect(p.name, 'Rice');
      expect(p.price, 5000);
      expect(p.quantity, 0);
      expect(p.description, '');
    });

    test('creates with all fields', () {
      final p = Product(
        id: 'p-1',
        name: 'Oil',
        description: 'Cooking oil',
        price: 2500,
        quantity: 10,
        categoryId: 'cat-1',
      );
      expect(p.id, 'p-1');
      expect(p.description, 'Cooking oil');
      expect(p.quantity, 10);
    });

    test('isInStock returns true when quantity > 0', () {
      final p = Product(name: 'A', price: 100, quantity: 5, categoryId: 'c');
      expect(p.isInStock, true);
    });

    test('isInStock returns false when quantity is 0', () {
      final p = Product(name: 'A', price: 100, quantity: 0, categoryId: 'c');
      expect(p.isInStock, false);
    });

    test('isLowStock returns true when 0 < quantity <= 5', () {
      expect(
        Product(name: 'A', price: 100, quantity: 1, categoryId: 'c').isLowStock,
        true,
      );
      expect(
        Product(name: 'A', price: 100, quantity: 5, categoryId: 'c').isLowStock,
        true,
      );
    });

    test('isLowStock returns false when quantity > 5', () {
      final p = Product(name: 'A', price: 100, quantity: 6, categoryId: 'c');
      expect(p.isLowStock, false);
    });

    test('isLowStock returns false when quantity is 0', () {
      final p = Product(name: 'A', price: 100, quantity: 0, categoryId: 'c');
      expect(p.isLowStock, false);
    });

    test('totalValue calculates price * quantity', () {
      final p = Product(name: 'A', price: 250.0, quantity: 4, categoryId: 'c');
      expect(p.totalValue, 1000.0);
    });

    test('totalValue is 0 when quantity is 0', () {
      final p = Product(name: 'A', price: 500.0, quantity: 0, categoryId: 'c');
      expect(p.totalValue, 0.0);
    });

    test('copyWith updates name', () {
      final p = Product(id: 'p-1', name: 'Old', price: 100, categoryId: 'c');
      final updated = p.copyWith(name: 'New');
      expect(updated.name, 'New');
      expect(updated.id, 'p-1');
      expect(updated.price, 100);
    });

    test('copyWith updates price', () {
      final p = Product(name: 'A', price: 100, categoryId: 'c');
      final updated = p.copyWith(price: 200);
      expect(updated.price, 200);
    });

    test('copyWith updates quantity', () {
      final p = Product(name: 'A', price: 100, quantity: 5, categoryId: 'c');
      final updated = p.copyWith(quantity: 10);
      expect(updated.quantity, 10);
    });

    test('copyWith updates categoryId', () {
      final p = Product(name: 'A', price: 100, categoryId: 'c1');
      final updated = p.copyWith(categoryId: 'c2');
      expect(updated.categoryId, 'c2');
    });

    test('copyWith preserves createdAt but updates updatedAt', () {
      final p = Product(name: 'A', price: 100, categoryId: 'c');
      final createdAt = p.createdAt;
      final updated = p.copyWith(name: 'B');
      expect(updated.createdAt, createdAt);
      expect(updated.updatedAt.isAfter(p.createdAt) ||
          updated.updatedAt.isAtSameMomentAs(p.createdAt), true);
    });

    test('toMap serializes correctly', () {
      final date = DateTime(2024, 1, 1);
      final p = Product(
        id: 'p-1',
        name: 'Rice',
        description: '5kg bag',
        price: 5000,
        quantity: 20,
        categoryId: 'cat-1',
        createdAt: date,
        updatedAt: date,
      );
      final map = p.toMap();
      expect(map['id'], 'p-1');
      expect(map['name'], 'Rice');
      expect(map['description'], '5kg bag');
      expect(map['price'], 5000);
      expect(map['quantity'], 20);
      expect(map['categoryId'], 'cat-1');
    });

    test('fromMap deserializes correctly', () {
      final map = {
        'id': 'p-2',
        'name': 'Oil',
        'description': 'Vegetable oil',
        'price': 2500,
        'quantity': 15,
        'categoryId': 'cat-2',
        'createdAt': '2024-01-01T00:00:00.000',
        'updatedAt': '2024-01-01T00:00:00.000',
      };
      final p = Product.fromMap(map);
      expect(p.id, 'p-2');
      expect(p.name, 'Oil');
      expect(p.price, 2500.0);
      expect(p.quantity, 15);
    });

    test('fromMap handles double price', () {
      final map = {
        'id': 'p-3',
        'name': 'Pen',
        'price': 1.5,
        'categoryId': 'cat-1',
        'createdAt': '2024-01-01T00:00:00.000',
        'updatedAt': '2024-01-01T00:00:00.000',
      };
      final p = Product.fromMap(map);
      expect(p.price, 1.5);
    });

    test('fromMap handles missing optional fields', () {
      final map = {
        'id': 'p-4',
        'name': 'Test',
        'price': 100,
        'categoryId': 'cat-1',
        'createdAt': '2024-01-01T00:00:00.000',
        'updatedAt': '2024-01-01T00:00:00.000',
      };
      final p = Product.fromMap(map);
      expect(p.description, '');
      expect(p.quantity, 0);
    });

    test('equality based on id', () {
      final p1 = Product(id: 'same', name: 'A', price: 100, categoryId: 'c');
      final p2 = Product(id: 'same', name: 'B', price: 200, categoryId: 'c');
      final p3 = Product(id: 'diff', name: 'A', price: 100, categoryId: 'c');
      expect(p1, p2);
      expect(p1, isNot(p3));
    });

    test('hashCode based on id', () {
      final p1 = Product(id: 'same', name: 'A', price: 100, categoryId: 'c');
      final p2 = Product(id: 'same', name: 'B', price: 200, categoryId: 'c');
      expect(p1.hashCode, p2.hashCode);
    });

    test('toString returns readable format', () {
      final p = Product(id: 'p-1', name: 'Rice', price: 5000, categoryId: 'c');
      expect(p.toString(), 'Product(id: p-1, name: Rice, price: 5000.0)');
    });

    test('roundtrip toMap/fromMap preserves data', () {
      final original = Product(
        name: 'Roundtrip',
        description: 'Test',
        price: 999.99,
        quantity: 42,
        categoryId: 'cat-99',
      );
      final restored = Product.fromMap(original.toMap());
      expect(restored.id, original.id);
      expect(restored.name, original.name);
      expect(restored.price, original.price);
      expect(restored.quantity, original.quantity);
      expect(restored.categoryId, original.categoryId);
    });
  });
}
