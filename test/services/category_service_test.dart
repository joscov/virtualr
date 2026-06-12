import 'package:flutter_test/flutter_test.dart';
import 'package:boutique_manager/models/category.dart';
import 'package:boutique_manager/services/category_service.dart';

void main() {
  late CategoryService service;

  setUp(() {
    service = CategoryService();
  });

  group('CategoryService', () {
    test('starts empty', () {
      expect(service.categories, isEmpty);
      expect(service.count, 0);
    });

    test('addCategory adds a category', () {
      final cat = Category(name: 'Food');
      service.addCategory(cat);
      expect(service.count, 1);
      expect(service.categories.first.name, 'Food');
    });

    test('addCategory throws on duplicate name', () {
      service.addCategory(Category(name: 'Food'));
      expect(
        () => service.addCategory(Category(name: 'Food')),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('addCategory throws on duplicate name case-insensitive', () {
      service.addCategory(Category(name: 'Food'));
      expect(
        () => service.addCategory(Category(name: 'food')),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('findById returns category when found', () {
      final cat = Category(name: 'Drinks');
      service.addCategory(cat);
      final found = service.findById(cat.id);
      expect(found, isNotNull);
      expect(found!.name, 'Drinks');
    });

    test('findById returns null when not found', () {
      expect(service.findById('nonexistent'), isNull);
    });

    test('findByName returns category when found', () {
      service.addCategory(Category(name: 'Electronics'));
      final found = service.findByName('electronics');
      expect(found, isNotNull);
      expect(found!.name, 'Electronics');
    });

    test('findByName returns null when not found', () {
      expect(service.findByName('nonexistent'), isNull);
    });

    test('updateCategory updates name', () {
      final cat = Category(name: 'Old Name');
      service.addCategory(cat);
      service.updateCategory(cat.id, name: 'New Name');
      expect(service.findById(cat.id)!.name, 'New Name');
    });

    test('updateCategory updates description', () {
      final cat = Category(name: 'Test', description: 'Old');
      service.addCategory(cat);
      service.updateCategory(cat.id, description: 'New');
      expect(service.findById(cat.id)!.description, 'New');
    });

    test('updateCategory throws when id not found', () {
      expect(
        () => service.updateCategory('nonexistent', name: 'X'),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('updateCategory throws on duplicate name', () {
      service.addCategory(Category(name: 'A'));
      final catB = Category(name: 'B');
      service.addCategory(catB);
      expect(
        () => service.updateCategory(catB.id, name: 'A'),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('updateCategory allows keeping same name', () {
      final cat = Category(name: 'Same');
      service.addCategory(cat);
      service.updateCategory(cat.id, name: 'Same', description: 'Updated');
      expect(service.findById(cat.id)!.description, 'Updated');
    });

    test('removeCategory removes existing category', () {
      final cat = Category(name: 'ToRemove');
      service.addCategory(cat);
      expect(service.count, 1);
      service.removeCategory(cat.id);
      expect(service.count, 0);
    });

    test('removeCategory with non-existent id does nothing', () {
      service.addCategory(Category(name: 'Keep'));
      service.removeCategory('nonexistent');
      expect(service.count, 1);
    });

    test('addSampleData populates categories', () {
      service.addSampleData();
      expect(service.count, 5);
      expect(service.findByName('Alimentation'), isNotNull);
      expect(service.findByName('Boissons'), isNotNull);
      expect(service.findByName('Hygiène'), isNotNull);
      expect(service.findByName('Papeterie'), isNotNull);
      expect(service.findByName('Électronique'), isNotNull);
    });

    test('addSampleData is idempotent', () {
      service.addSampleData();
      service.addSampleData();
      expect(service.count, 5);
    });

    test('categories list is unmodifiable', () {
      service.addCategory(Category(name: 'Test'));
      expect(
        () => service.categories.add(Category(name: 'Hack')),
        throwsA(isA<UnsupportedError>()),
      );
    });

    test('notifies listeners on addCategory', () {
      int notifyCount = 0;
      service.addListener(() => notifyCount++);
      service.addCategory(Category(name: 'Test'));
      expect(notifyCount, 1);
    });

    test('notifies listeners on updateCategory', () {
      final cat = Category(name: 'Test');
      service.addCategory(cat);
      int notifyCount = 0;
      service.addListener(() => notifyCount++);
      service.updateCategory(cat.id, name: 'Updated');
      expect(notifyCount, 1);
    });

    test('notifies listeners on removeCategory', () {
      final cat = Category(name: 'Test');
      service.addCategory(cat);
      int notifyCount = 0;
      service.addListener(() => notifyCount++);
      service.removeCategory(cat.id);
      expect(notifyCount, 1);
    });
  });
}
