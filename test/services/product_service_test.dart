import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:boutique_manager/models/product.dart';
import 'package:boutique_manager/services/product_service.dart';
import 'package:boutique_manager/services/database_helper.dart';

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

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfiNoIsolate;
  });

  setUp(() async {
    await DatabaseHelper.close();
    await DatabaseHelper.initializeForTest();
    service = ProductService();
  });

  tearDown(() async {
    await DatabaseHelper.close();
  });

  group('ProductService', () {
    test('starts empty', () {
      expect(service.products, isEmpty);
      expect(service.count, 0);
    });

    test('addProduct adds a product', () async {
      await service.addProduct(makeProduct(name: 'Rice'));
      expect(service.count, 1);
      expect(service.products.first.name, 'Rice');
    });

    test('addProduct adds multiple products', () async {
      await service.addProduct(makeProduct(name: 'A'));
      await service.addProduct(makeProduct(name: 'B'));
      await service.addProduct(makeProduct(name: 'C'));
      expect(service.count, 3);
    });

    test('findById returns product when found', () async {
      final p = makeProduct(id: 'p-1', name: 'Rice');
      await service.addProduct(p);
      expect(service.findById('p-1')?.name, 'Rice');
    });

    test('findById returns null when not found', () {
      expect(service.findById('nonexistent'), isNull);
    });

    test('findByCategory returns matching products', () async {
      await service.addProduct(makeProduct(name: 'A', categoryId: 'cat-1'));
      await service.addProduct(makeProduct(name: 'B', categoryId: 'cat-2'));
      await service.addProduct(makeProduct(name: 'C', categoryId: 'cat-1'));
      final results = service.findByCategory('cat-1');
      expect(results.length, 2);
    });

    test('findByCategory returns empty for unknown category', () async {
      await service.addProduct(makeProduct(categoryId: 'cat-1'));
      expect(service.findByCategory('cat-99'), isEmpty);
    });

    test('search finds by name', () async {
      await service.addProduct(makeProduct(name: 'Riz 5kg'));
      await service.addProduct(makeProduct(name: 'Huile'));
      expect(service.search('riz').length, 1);
      expect(service.search('riz').first.name, 'Riz 5kg');
    });

    test('search finds by description', () async {
      await service.addProduct(Product(
        name: 'A',
        description: 'Organic rice',
        price: 100,
        categoryId: 'c',
      ));
      expect(service.search('organic').length, 1);
    });

    test('search is case insensitive', () async {
      await service.addProduct(makeProduct(name: 'RICE'));
      expect(service.search('rice').length, 1);
    });

    test('search returns empty for no match', () async {
      await service.addProduct(makeProduct(name: 'Rice'));
      expect(service.search('xyz'), isEmpty);
    });

    test('inStockCount returns products with quantity > 0', () async {
      await service.addProduct(makeProduct(quantity: 10));
      await service.addProduct(makeProduct(quantity: 0));
      await service.addProduct(makeProduct(quantity: 5));
      expect(service.inStockCount, 2);
    });

    test('outOfStockCount returns products with quantity 0', () async {
      await service.addProduct(makeProduct(quantity: 10));
      await service.addProduct(makeProduct(quantity: 0));
      await service.addProduct(makeProduct(quantity: 0));
      expect(service.outOfStockCount, 2);
    });

    test('lowStockCount returns products with 0 < quantity <= 5', () async {
      await service.addProduct(makeProduct(quantity: 3));
      await service.addProduct(makeProduct(quantity: 5));
      await service.addProduct(makeProduct(quantity: 10));
      await service.addProduct(makeProduct(quantity: 0));
      expect(service.lowStockCount, 2);
    });

    test('totalInventoryValue sums all product values', () async {
      await service.addProduct(makeProduct(price: 100, quantity: 5));
      await service.addProduct(makeProduct(price: 200, quantity: 3));
      expect(service.totalInventoryValue, 1100);
    });

    test('totalInventoryValue is 0 when empty', () {
      expect(service.totalInventoryValue, 0.0);
    });

    test('updateProduct updates name', () async {
      final p = makeProduct(id: 'p-1', name: 'Old');
      await service.addProduct(p);
      await service.updateProduct('p-1', name: 'New');
      expect(service.findById('p-1')!.name, 'New');
    });

    test('updateProduct updates price', () async {
      final p = makeProduct(id: 'p-1', price: 100);
      await service.addProduct(p);
      await service.updateProduct('p-1', price: 200);
      expect(service.findById('p-1')!.price, 200);
    });

    test('updateProduct updates quantity', () async {
      final p = makeProduct(id: 'p-1', quantity: 5);
      await service.addProduct(p);
      await service.updateProduct('p-1', quantity: 20);
      expect(service.findById('p-1')!.quantity, 20);
    });

    test('updateProduct throws when id not found', () {
      expect(
        () => service.updateProduct('nonexistent', name: 'X'),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('removeProduct removes existing product', () async {
      final p = makeProduct(id: 'p-1');
      await service.addProduct(p);
      await service.removeProduct('p-1');
      expect(service.count, 0);
    });

    test('removeProduct with non-existent id does nothing', () async {
      await service.addProduct(makeProduct());
      await service.removeProduct('nonexistent');
      expect(service.count, 1);
    });

    test('reduceStock reduces quantity', () async {
      final p = makeProduct(id: 'p-1', quantity: 10);
      await service.addProduct(p);
      final result = await service.reduceStock('p-1', 3);
      expect(result, true);
      expect(service.findById('p-1')!.quantity, 7);
    });

    test('reduceStock returns false when insufficient stock', () async {
      final p = makeProduct(id: 'p-1', quantity: 2);
      await service.addProduct(p);
      final result = await service.reduceStock('p-1', 5);
      expect(result, false);
      expect(service.findById('p-1')!.quantity, 2);
    });

    test('reduceStock returns false for nonexistent product', () async {
      expect(await service.reduceStock('nonexistent', 1), false);
    });

    test('reduceStock to zero', () async {
      final p = makeProduct(id: 'p-1', quantity: 5);
      await service.addProduct(p);
      expect(await service.reduceStock('p-1', 5), true);
      expect(service.findById('p-1')!.quantity, 0);
    });

    test('addStock increases quantity', () async {
      final p = makeProduct(id: 'p-1', quantity: 5);
      await service.addProduct(p);
      await service.addStock('p-1', 10);
      expect(service.findById('p-1')!.quantity, 15);
    });

    test('addStock throws for nonexistent product', () {
      expect(
        () => service.addStock('nonexistent', 5),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('addSampleData populates products', () async {
      await service.addSampleData(['cat-1', 'cat-2', 'cat-3', 'cat-4']);
      expect(service.count, 6);
    });

    test('addSampleData does nothing with < 3 categories', () async {
      await service.addSampleData(['cat-1', 'cat-2']);
      expect(service.count, 0);
    });

    test('products list is unmodifiable', () async {
      await service.addProduct(makeProduct());
      expect(
        () => service.products.add(makeProduct()),
        throwsA(isA<UnsupportedError>()),
      );
    });

    test('notifies listeners on addProduct', () async {
      int count = 0;
      service.addListener(() => count++);
      await service.addProduct(makeProduct());
      expect(count, 1);
    });

    test('notifies listeners on updateProduct', () async {
      final p = makeProduct(id: 'p-1');
      await service.addProduct(p);
      int count = 0;
      service.addListener(() => count++);
      await service.updateProduct('p-1', name: 'Updated');
      expect(count, 1);
    });

    test('notifies listeners on removeProduct', () async {
      final p = makeProduct(id: 'p-1');
      await service.addProduct(p);
      int count = 0;
      service.addListener(() => count++);
      await service.removeProduct('p-1');
      expect(count, 1);
    });

    test('notifies listeners on reduceStock', () async {
      final p = makeProduct(id: 'p-1', quantity: 10);
      await service.addProduct(p);
      int count = 0;
      service.addListener(() => count++);
      await service.reduceStock('p-1', 3);
      expect(count, 1);
    });

    test('notifies listeners on addStock', () async {
      final p = makeProduct(id: 'p-1', quantity: 5);
      await service.addProduct(p);
      int count = 0;
      service.addListener(() => count++);
      await service.addStock('p-1', 5);
      expect(count, 1);
    });

    test('loadFromDatabase restores persisted data', () async {
      await service.addProduct(makeProduct(id: 'p-1', name: 'Persisted'));
      final newService = ProductService();
      await newService.loadFromDatabase();
      expect(newService.count, 1);
      expect(newService.findById('p-1')?.name, 'Persisted');
    });
  });
}
