import 'package:flutter_test/flutter_test.dart';
import 'package:boutique_manager/models/product.dart';
import 'package:boutique_manager/services/product_service.dart';

void main() {
  late ProductService service;

  Product makeProduct({
    String? id,
    String name = 'Test',
    double price = 1000,
    int quantity = 10,
    String categoryId = 'cat-1',
  }) =>
      Product(
        id: id,
        name: name,
        price: price,
        quantity: quantity,
        categoryId: categoryId,
      );

  setUp(() {
    service = ProductService();
  });

  group('ProductService', () {
    test('starts empty', () {
      expect(service.products, isEmpty);
      expect(service.count, 0);
    });

    test('addProduct adds a product', () {
      service.addProduct(makeProduct(name: 'Rice'));
      expect(service.count, 1);
      expect(service.products.first.name, 'Rice');
    });

    test('addProduct adds multiple products', () {
      service.addProduct(makeProduct(name: 'A'));
      service.addProduct(makeProduct(name: 'B'));
      service.addProduct(makeProduct(name: 'C'));
      expect(service.count, 3);
    });

    test('findById returns product when found', () {
      final p = makeProduct(id: 'p-1', name: 'Rice');
      service.addProduct(p);
      expect(service.findById('p-1')?.name, 'Rice');
    });

    test('findById returns null when not found', () {
      expect(service.findById('nonexistent'), isNull);
    });

    test('findByCategory returns matching products', () {
      service.addProduct(makeProduct(name: 'A', categoryId: 'cat-1'));
      service.addProduct(makeProduct(name: 'B', categoryId: 'cat-2'));
      service.addProduct(makeProduct(name: 'C', categoryId: 'cat-1'));
      final results = service.findByCategory('cat-1');
      expect(results.length, 2);
    });

    test('findByCategory returns empty for unknown category', () {
      service.addProduct(makeProduct(categoryId: 'cat-1'));
      expect(service.findByCategory('cat-99'), isEmpty);
    });

    test('search finds by name', () {
      service.addProduct(makeProduct(name: 'Riz 5kg'));
      service.addProduct(makeProduct(name: 'Huile'));
      expect(service.search('riz').length, 1);
      expect(service.search('riz').first.name, 'Riz 5kg');
    });

    test('search finds by description', () {
      service.addProduct(Product(
        name: 'A',
        description: 'Organic rice',
        price: 100,
        categoryId: 'c',
      ));
      expect(service.search('organic').length, 1);
    });

    test('search is case insensitive', () {
      service.addProduct(makeProduct(name: 'RICE'));
      expect(service.search('rice').length, 1);
    });

    test('search returns empty for no match', () {
      service.addProduct(makeProduct(name: 'Rice'));
      expect(service.search('xyz'), isEmpty);
    });

    test('inStockCount returns products with quantity > 0', () {
      service.addProduct(makeProduct(quantity: 10));
      service.addProduct(makeProduct(quantity: 0));
      service.addProduct(makeProduct(quantity: 5));
      expect(service.inStockCount, 2);
    });

    test('outOfStockCount returns products with quantity 0', () {
      service.addProduct(makeProduct(quantity: 10));
      service.addProduct(makeProduct(quantity: 0));
      service.addProduct(makeProduct(quantity: 0));
      expect(service.outOfStockCount, 2);
    });

    test('lowStockCount returns products with 0 < quantity <= 5', () {
      service.addProduct(makeProduct(quantity: 3));
      service.addProduct(makeProduct(quantity: 5));
      service.addProduct(makeProduct(quantity: 10));
      service.addProduct(makeProduct(quantity: 0));
      expect(service.lowStockCount, 2);
    });

    test('totalInventoryValue sums all product values', () {
      service.addProduct(makeProduct(price: 100, quantity: 5));
      service.addProduct(makeProduct(price: 200, quantity: 3));
      expect(service.totalInventoryValue, 1100);
    });

    test('totalInventoryValue is 0 when empty', () {
      expect(service.totalInventoryValue, 0.0);
    });

    test('updateProduct updates name', () {
      final p = makeProduct(id: 'p-1', name: 'Old');
      service.addProduct(p);
      service.updateProduct('p-1', name: 'New');
      expect(service.findById('p-1')!.name, 'New');
    });

    test('updateProduct updates price', () {
      final p = makeProduct(id: 'p-1', price: 100);
      service.addProduct(p);
      service.updateProduct('p-1', price: 200);
      expect(service.findById('p-1')!.price, 200);
    });

    test('updateProduct updates quantity', () {
      final p = makeProduct(id: 'p-1', quantity: 5);
      service.addProduct(p);
      service.updateProduct('p-1', quantity: 20);
      expect(service.findById('p-1')!.quantity, 20);
    });

    test('updateProduct throws when id not found', () {
      expect(
        () => service.updateProduct('nonexistent', name: 'X'),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('removeProduct removes existing product', () {
      final p = makeProduct(id: 'p-1');
      service.addProduct(p);
      service.removeProduct('p-1');
      expect(service.count, 0);
    });

    test('removeProduct with non-existent id does nothing', () {
      service.addProduct(makeProduct());
      service.removeProduct('nonexistent');
      expect(service.count, 1);
    });

    test('reduceStock reduces quantity', () {
      final p = makeProduct(id: 'p-1', quantity: 10);
      service.addProduct(p);
      final result = service.reduceStock('p-1', 3);
      expect(result, true);
      expect(service.findById('p-1')!.quantity, 7);
    });

    test('reduceStock returns false when insufficient stock', () {
      final p = makeProduct(id: 'p-1', quantity: 2);
      service.addProduct(p);
      final result = service.reduceStock('p-1', 5);
      expect(result, false);
      expect(service.findById('p-1')!.quantity, 2);
    });

    test('reduceStock returns false for nonexistent product', () {
      expect(service.reduceStock('nonexistent', 1), false);
    });

    test('reduceStock to zero', () {
      final p = makeProduct(id: 'p-1', quantity: 5);
      service.addProduct(p);
      expect(service.reduceStock('p-1', 5), true);
      expect(service.findById('p-1')!.quantity, 0);
    });

    test('addStock increases quantity', () {
      final p = makeProduct(id: 'p-1', quantity: 5);
      service.addProduct(p);
      service.addStock('p-1', 10);
      expect(service.findById('p-1')!.quantity, 15);
    });

    test('addStock throws for nonexistent product', () {
      expect(
        () => service.addStock('nonexistent', 5),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('addSampleData populates products', () {
      service.addSampleData(['cat-1', 'cat-2', 'cat-3', 'cat-4']);
      expect(service.count, 6);
    });

    test('addSampleData does nothing with < 3 categories', () {
      service.addSampleData(['cat-1', 'cat-2']);
      expect(service.count, 0);
    });

    test('products list is unmodifiable', () {
      service.addProduct(makeProduct());
      expect(
        () => service.products.add(makeProduct()),
        throwsA(isA<UnsupportedError>()),
      );
    });

    test('notifies listeners on addProduct', () {
      int count = 0;
      service.addListener(() => count++);
      service.addProduct(makeProduct());
      expect(count, 1);
    });

    test('notifies listeners on updateProduct', () {
      final p = makeProduct(id: 'p-1');
      service.addProduct(p);
      int count = 0;
      service.addListener(() => count++);
      service.updateProduct('p-1', name: 'Updated');
      expect(count, 1);
    });

    test('notifies listeners on removeProduct', () {
      final p = makeProduct(id: 'p-1');
      service.addProduct(p);
      int count = 0;
      service.addListener(() => count++);
      service.removeProduct('p-1');
      expect(count, 1);
    });

    test('notifies listeners on reduceStock', () {
      final p = makeProduct(id: 'p-1', quantity: 10);
      service.addProduct(p);
      int count = 0;
      service.addListener(() => count++);
      service.reduceStock('p-1', 3);
      expect(count, 1);
    });

    test('notifies listeners on addStock', () {
      final p = makeProduct(id: 'p-1', quantity: 5);
      service.addProduct(p);
      int count = 0;
      service.addListener(() => count++);
      service.addStock('p-1', 5);
      expect(count, 1);
    });
  });
}
