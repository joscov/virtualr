import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../models/sale.dart';
import 'database_helper.dart';

class SaleService extends ChangeNotifier {
  final List<Sale> _sales = [];

  List<Sale> get sales => List.unmodifiable(_sales);

  int get count => _sales.length;

  double get totalRevenue => _sales.fold(0.0, (sum, s) => sum + s.total);

  Future<void> loadFromDatabase() async {
    final rows = await DatabaseHelper.getSales();
    _sales.clear();
    for (final row in rows) {
      final saleMap = {
        'id': row['id'],
        'items': jsonDecode(row['items'] as String),
        'date': row['date'],
        'customerName': row['customerName'],
      };
      _sales.add(Sale.fromMap(saleMap));
    }
    notifyListeners();
  }

  Future<void> addSale(Sale sale) async {
    _sales.add(sale);
    await DatabaseHelper.insertSale(sale.toMap());
    notifyListeners();
  }

  Sale? findById(String id) {
    try {
      return _sales.firstWhere((s) => s.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<void> removeSale(String id) async {
    _sales.removeWhere((s) => s.id == id);
    await DatabaseHelper.deleteSale(id);
    notifyListeners();
  }

  List<Sale> getSalesByDate(DateTime date) {
    return _sales
        .where(
          (s) =>
              s.date.year == date.year &&
              s.date.month == date.month &&
              s.date.day == date.day,
        )
        .toList();
  }

  List<Sale> getSalesBetween(DateTime start, DateTime end) {
    return _sales
        .where((s) => s.date.isAfter(start) && s.date.isBefore(end))
        .toList();
  }

  double getRevenueByDate(DateTime date) {
    return getSalesByDate(date).fold(0.0, (sum, s) => sum + s.total);
  }

  double getRevenueBetween(DateTime start, DateTime end) {
    return getSalesBetween(start, end).fold(0.0, (sum, s) => sum + s.total);
  }

  List<Sale> getRecentSales({int limit = 10}) {
    final sorted = List<Sale>.from(_sales)
      ..sort((a, b) => b.date.compareTo(a.date));
    return sorted.take(limit).toList();
  }

  Map<String, double> getRevenueByProduct() {
    final revenueMap = <String, double>{};
    for (final sale in _sales) {
      for (final item in sale.items) {
        revenueMap[item.productName] =
            (revenueMap[item.productName] ?? 0) + item.subtotal;
      }
    }
    return revenueMap;
  }

  int getTotalItemsSold() {
    return _sales.fold(0, (sum, s) => sum + s.totalItems);
  }
}
