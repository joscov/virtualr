import 'package:flutter_test/flutter_test.dart';
import 'package:boutique_manager/models/category.dart';

void main() {
  group('Category', () {
    test('creates with auto-generated id', () {
      final cat = Category(name: 'Test');
      expect(cat.id, isNotEmpty);
      expect(cat.name, 'Test');
      expect(cat.description, '');
    });

    test('creates with custom id', () {
      final cat = Category(id: 'custom-id', name: 'Test');
      expect(cat.id, 'custom-id');
    });

    test('creates with description', () {
      final cat = Category(name: 'Food', description: 'All food items');
      expect(cat.description, 'All food items');
    });

    test('createdAt defaults to now', () {
      final before = DateTime.now();
      final cat = Category(name: 'Test');
      final after = DateTime.now();
      expect(cat.createdAt.isAfter(before.subtract(const Duration(seconds: 1))), true);
      expect(cat.createdAt.isBefore(after.add(const Duration(seconds: 1))), true);
    });

    test('createdAt uses provided value', () {
      final date = DateTime(2024, 1, 15);
      final cat = Category(name: 'Test', createdAt: date);
      expect(cat.createdAt, date);
    });

    test('copyWith creates new instance with updated name', () {
      final cat = Category(id: 'id-1', name: 'Original');
      final updated = cat.copyWith(name: 'Updated');
      expect(updated.id, 'id-1');
      expect(updated.name, 'Updated');
      expect(updated.createdAt, cat.createdAt);
    });

    test('copyWith creates new instance with updated description', () {
      final cat = Category(name: 'Test', description: 'Old');
      final updated = cat.copyWith(description: 'New');
      expect(updated.description, 'New');
      expect(updated.name, 'Test');
    });

    test('copyWith preserves fields when not specified', () {
      final cat = Category(name: 'Test', description: 'Desc');
      final updated = cat.copyWith();
      expect(updated.name, 'Test');
      expect(updated.description, 'Desc');
    });

    test('toMap serializes correctly', () {
      final date = DateTime(2024, 6, 1, 12, 0);
      final cat = Category(
        id: 'cat-1',
        name: 'Electronics',
        description: 'Electronic items',
        createdAt: date,
      );
      final map = cat.toMap();
      expect(map['id'], 'cat-1');
      expect(map['name'], 'Electronics');
      expect(map['description'], 'Electronic items');
      expect(map['createdAt'], date.toIso8601String());
    });

    test('fromMap deserializes correctly', () {
      final map = {
        'id': 'cat-2',
        'name': 'Books',
        'description': 'Book items',
        'createdAt': '2024-06-01T12:00:00.000',
      };
      final cat = Category.fromMap(map);
      expect(cat.id, 'cat-2');
      expect(cat.name, 'Books');
      expect(cat.description, 'Book items');
    });

    test('fromMap handles missing description', () {
      final map = {
        'id': 'cat-3',
        'name': 'Test',
        'createdAt': '2024-01-01T00:00:00.000',
      };
      final cat = Category.fromMap(map);
      expect(cat.description, '');
    });

    test('equality based on id', () {
      final cat1 = Category(id: 'same-id', name: 'Name1');
      final cat2 = Category(id: 'same-id', name: 'Name2');
      final cat3 = Category(id: 'diff-id', name: 'Name1');
      expect(cat1, cat2);
      expect(cat1, isNot(cat3));
    });

    test('hashCode based on id', () {
      final cat1 = Category(id: 'same-id', name: 'A');
      final cat2 = Category(id: 'same-id', name: 'B');
      expect(cat1.hashCode, cat2.hashCode);
    });

    test('toString returns readable format', () {
      final cat = Category(id: 'cat-1', name: 'Food');
      expect(cat.toString(), 'Category(id: cat-1, name: Food)');
    });

    test('roundtrip toMap/fromMap preserves data', () {
      final original = Category(
        name: 'Roundtrip',
        description: 'Test roundtrip',
      );
      final restored = Category.fromMap(original.toMap());
      expect(restored.id, original.id);
      expect(restored.name, original.name);
      expect(restored.description, original.description);
    });
  });
}
