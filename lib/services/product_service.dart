import 'package:flutter/foundation.dart';
import '../models/product.dart';
import 'database_helper.dart';

class ProductService extends ChangeNotifier {
  final List<Product> _products = [];

  List<Product> get products => List.unmodifiable(_products);

  int get count => _products.length;

  int get inStockCount => _products.where((p) => p.isInStock).length;

  int get outOfStockCount => _products.where((p) => !p.isInStock).length;

  int get lowStockCount => _products.where((p) => p.isLowStock).length;

  double get totalInventoryValue =>
      _products.fold(0.0, (sum, p) => sum + p.totalValue);

  Future<void> loadFromDatabase() async {
    final rows = await DatabaseHelper.getProducts();
    _products.clear();
    for (final row in rows) {
      _products.add(Product.fromMap(row));
    }
    notifyListeners();
  }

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

  Future<void> addProduct(Product product) async {
    _products.add(product);
    await DatabaseHelper.insertProduct(product.toMap());
    notifyListeners();
  }

  Future<void> updateProduct(
    String id, {
    String? name,
    String? description,
    double? price,
    int? quantity,
    String? categoryId,
  }) async {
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
    await DatabaseHelper.updateProduct(id, _products[index].toMap());
    notifyListeners();
  }

  Future<void> removeProduct(String id) async {
    _products.removeWhere((p) => p.id == id);
    await DatabaseHelper.deleteProduct(id);
    notifyListeners();
  }

  Future<bool> reduceStock(String productId, int quantity) async {
    final index = _products.indexWhere((p) => p.id == productId);
    if (index == -1) return false;
    final product = _products[index];
    if (product.quantity < quantity) return false;
    _products[index] = product.copyWith(quantity: product.quantity - quantity);
    await DatabaseHelper.updateProduct(productId, _products[index].toMap());
    notifyListeners();
    return true;
  }

  Future<void> addStock(String productId, int quantity) async {
    final index = _products.indexWhere((p) => p.id == productId);
    if (index == -1) {
      throw ArgumentError('Produit non trouvé');
    }
    final product = _products[index];
    _products[index] = product.copyWith(quantity: product.quantity + quantity);
    await DatabaseHelper.updateProduct(productId, _products[index].toMap());
    notifyListeners();
  }

  Future<void> addSampleData(List<String> categoryIds) async {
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
      await DatabaseHelper.insertProduct(product.toMap());
    }
    notifyListeners();
  }
}
