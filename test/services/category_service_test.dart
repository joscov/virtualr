import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:boutique_manager/models/category.dart';
import 'package:boutique_manager/services/category_service.dart';
import 'package:boutique_manager/services/database_helper.dart';

void main() {
  late CategoryService service;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfiNoIsolate;
  });

  setUp(() async {
    await DatabaseHelper.close();
    await DatabaseHelper.initializeForTest();
    service = CategoryService();
  });

  tearDown(() async {
    await DatabaseHelper.close();
  });

  group('CategoryService', () {
    test('starts empty', () {
      expect(service.categories, isEmpty);
      expect(service.count, 0);
    });

    test('addCategory adds a category', () async {
      final cat = Category(name: 'Food');
      await service.addCategory(cat);
      expect(service.count, 1);
      expect(service.categories.first.name, 'Food');
    });

    test('addCategory throws on duplicate name', () async {
      await service.addCategory(Category(name: 'Food'));
      expect(
        () => service.addCategory(Category(name: 'Food')),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('addCategory throws on duplicate name case-insensitive', () async {
      await service.addCategory(Category(name: 'Food'));
      expect(
        () => service.addCategory(Category(name: 'food')),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('findById returns category when found', () async {
      final cat = Category(name: 'Drinks');
      await service.addCategory(cat);
      final found = service.findById(cat.id);
      expect(found, isNotNull);
      expect(found!.name, 'Drinks');
    });

    test('findById returns null when not found', () {
      expect(service.findById('nonexistent'), isNull);
    });

    test('findByName returns category when found', () async {
      await service.addCategory(Category(name: 'Electronics'));
      final found = service.findByName('electronics');
      expect(found, isNotNull);
      expect(found!.name, 'Electronics');
    });

    test('findByName returns null when not found', () {
      expect(service.findByName('nonexistent'), isNull);
    });

    test('updateCategory updates name', () async {
      final cat = Category(name: 'Old Name');
      await service.addCategory(cat);
      await service.updateCategory(cat.id, name: 'New Name');
      expect(service.findById(cat.id)!.name, 'New Name');
    });

    test('updateCategory updates description', () async {
      final cat = Category(name: 'Test', description: 'Old');
      await service.addCategory(cat);
      await service.updateCategory(cat.id, description: 'New');
      expect(service.findById(cat.id)!.description, 'New');
    });

    test('updateCategory throws when id not found', () {
      expect(
        () => service.updateCategory('nonexistent', name: 'X'),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('updateCategory throws on duplicate name', () async {
      await service.addCategory(Category(name: 'A'));
      final catB = Category(name: 'B');
      await service.addCategory(catB);
      expect(
        () => service.updateCategory(catB.id, name: 'A'),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('updateCategory allows keeping same name', () async {
      final cat = Category(name: 'Same');
      await service.addCategory(cat);
      await service.updateCategory(cat.id, name: 'Same', description: 'Updated');
      expect(service.findById(cat.id)!.description, 'Updated');
    });

    test('removeCategory removes existing category', () async {
      final cat = Category(name: 'ToRemove');
      await service.addCategory(cat);
      expect(service.count, 1);
      await service.removeCategory(cat.id);
      expect(service.count, 0);
    });

    test('removeCategory with non-existent id does nothing', () async {
      await service.addCategory(Category(name: 'Keep'));
      await service.removeCategory('nonexistent');
      expect(service.count, 1);
    });

    test('addSampleData populates categories', () async {
      await service.addSampleData();
      expect(service.count, 5);
      expect(service.findByName('Alimentation'), isNotNull);
      expect(service.findByName('Boissons'), isNotNull);
      expect(service.findByName('Hygiène'), isNotNull);
      expect(service.findByName('Papeterie'), isNotNull);
      expect(service.findByName('Électronique'), isNotNull);
    });

    test('addSampleData is idempotent', () async {
      await service.addSampleData();
      await service.addSampleData();
      expect(service.count, 5);
    });

    test('categories list is unmodifiable', () async {
      await service.addCategory(Category(name: 'Test'));
      expect(
        () => service.categories.add(Category(name: 'Hack')),
        throwsA(isA<UnsupportedError>()),
      );
    });

    test('notifies listeners on addCategory', () async {
      int notifyCount = 0;
      service.addListener(() => notifyCount++);
      await service.addCategory(Category(name: 'Test'));
      expect(notifyCount, 1);
    });

    test('notifies listeners on updateCategory', () async {
      final cat = Category(name: 'Test');
      await service.addCategory(cat);
      int notifyCount = 0;
      service.addListener(() => notifyCount++);
      await service.updateCategory(cat.id, name: 'Updated');
      expect(notifyCount, 1);
    });

    test('notifies listeners on removeCategory', () async {
      final cat = Category(name: 'Test');
      await service.addCategory(cat);
      int notifyCount = 0;
      service.addListener(() => notifyCount++);
      await service.removeCategory(cat.id);
      expect(notifyCount, 1);
    });

    test('loadFromDatabase restores persisted data', () async {
      await service.addCategory(Category(name: 'Persisted'));
      final newService = CategoryService();
      await newService.loadFromDatabase();
      expect(newService.count, 1);
      expect(newService.findByName('Persisted'), isNotNull);
    });
  });
}
