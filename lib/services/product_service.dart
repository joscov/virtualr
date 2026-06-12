import 'package:flutter/foundation.dart';
import '../models/product.dart';

class ProductService extends ChangeNotifier {
  final List<Product> _products = [];

  List<Product> get products => List.unmodifiable(_products);

  int get count => _products.length;

  int get inStockCount => _products.where((p) => p.isInStock).length;

  int get outOfStockCount => _products.where((p) => !p.isInStock).length;

  int get lowStockCount => _products.where((p) => p.isLowStock).length;

  double get totalInventoryValue =>
      _products.fold(0.0, (sum, p) => sum + p.totalValue);

  Product? findById(String id) {
    try {
      return _products.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }

  List<Product> findByCategory(String categoryId) {
    return _products.where((p) => p.categoryId == categoryId).toList();
  }

  List<Product> search(String query) {
    final lowerQuery = query.toLowerCase();
    return _products
        .where(
          (p) =>
              p.name.toLowerCase().contains(lowerQuery) ||
              p.description.toLowerCase().contains(lowerQuery),
        )
        .toList();
  }

  void addProduct(Product product) {
    _products.add(product);
    notifyListeners();
  }

  void updateProduct(
    String id, {
    String? name,
    String? description,
    double? price,
    int? quantity,
    String? categoryId,
  }) {
    final index = _products.indexWhere((p) => p.id == id);
    if (index == -1) {
      throw ArgumentError('Produit non trouvé');
    }
    _products[index] = _products[index].copyWith(
      name: name,
      description: description,
      price: price,
      quantity: quantity,
      categoryId: categoryId,
    );
    notifyListeners();
  }

  void removeProduct(String id) {
    _products.removeWhere((p) => p.id == id);
    notifyListeners();
  }

  bool reduceStock(String productId, int quantity) {
    final index = _products.indexWhere((p) => p.id == productId);
    if (index == -1) return false;
    final product = _products[index];
    if (product.quantity < quantity) return false;
    _products[index] = product.copyWith(quantity: product.quantity - quantity);
    notifyListeners();
    return true;
  }

  void addStock(String productId, int quantity) {
    final index = _products.indexWhere((p) => p.id == productId);
    if (index == -1) {
      throw ArgumentError('Produit non trouvé');
    }
    final product = _products[index];
    _products[index] = product.copyWith(quantity: product.quantity + quantity);
    notifyListeners();
  }

  void addSampleData(List<String> categoryIds) {
    if (categoryIds.length < 3) return;
    final samples = [
      Product(
        name: 'Riz 5kg',
        description: 'Sac de riz de 5kg',
        price: 5000,
        quantity: 20,
        categoryId: categoryIds[0],
      ),
      Product(
        name: 'Huile 1L',
        description: 'Bouteille d\'huile végétale 1L',
        price: 2500,
        quantity: 15,
        categoryId: categoryIds[0],
      ),
      Product(
        name: 'Coca-Cola 1.5L',
        description: 'Bouteille de Coca-Cola 1.5L',
        price: 1500,
        quantity: 30,
        categoryId: categoryIds[1],
      ),
      Product(
        name: 'Eau minérale 1.5L',
        description: 'Pack d\'eau minérale',
        price: 500,
        quantity: 50,
        categoryId: categoryIds[1],
      ),
      Product(
        name: 'Savon',
        description: 'Savon de toilette',
        price: 800,
        quantity: 25,
        categoryId: categoryIds[2],
      ),
      Product(
        name: 'Stylo BIC',
        description: 'Stylo à bille bleu',
        price: 300,
        quantity: 3,
        categoryId: categoryIds.length > 3 ? categoryIds[3] : categoryIds[0],
      ),
    ];
    for (final product in samples) {
      _products.add(product);
    }
    notifyListeners();
  }
}
