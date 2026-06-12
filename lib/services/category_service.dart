import 'package:flutter/foundation.dart' hide Category;
import '../models/category.dart';

class CategoryService extends ChangeNotifier {
  final List<Category> _categories = [];

  List<Category> get categories => List.unmodifiable(_categories);

  int get count => _categories.length;

  Category? findById(String id) {
    for (final c in _categories) {
      if (c.id == id) return c;
    }
    return null;
  }

  Category? findByName(String name) {
    for (final c in _categories) {
      if (c.name.toLowerCase() == name.toLowerCase()) return c;
    }
    return null;
  }

  void addCategory(Category category) {
    if (findByName(category.name) != null) {
      throw ArgumentError('Une catégorie avec ce nom existe déjà');
    }
    _categories.add(category);
    notifyListeners();
  }

  void updateCategory(String id, {String? name, String? description}) {
    final index = _categories.indexWhere((c) => c.id == id);
    if (index == -1) {
      throw ArgumentError('Catégorie non trouvée');
    }
    if (name != null) {
      final existing = findByName(name);
      if (existing != null && existing.id != id) {
        throw ArgumentError('Une catégorie avec ce nom existe déjà');
      }
    }
    _categories[index] = _categories[index].copyWith(
      name: name,
      description: description,
    );
    notifyListeners();
  }

  void removeCategory(String id) {
    _categories.removeWhere((c) => c.id == id);
    notifyListeners();
  }

  void addSampleData() {
    final samples = [
      Category(name: 'Alimentation', description: 'Produits alimentaires'),
      Category(name: 'Boissons', description: 'Boissons diverses'),
      Category(name: 'Hygiène', description: "Produits d'hygiène"),
      Category(name: 'Papeterie', description: 'Fournitures de bureau'),
      Category(name: 'Électronique', description: 'Accessoires électroniques'),
    ];
    for (final cat in samples) {
      if (findByName(cat.name) == null) {
        _categories.add(cat);
      }
    }
    notifyListeners();
  }
}
