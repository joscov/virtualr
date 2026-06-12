import 'package:flutter/foundation.dart';
import '../models/sale.dart';

class SaleService extends ChangeNotifier {
  final List<Sale> _sales = [];

  List<Sale> get sales => List.unmodifiable(_sales);

  int get count => _sales.length;

  double get totalRevenue => _sales.fold(0.0, (sum, s) => sum + s.total);

  void addSale(Sale sale) {
    _sales.add(sale);
    notifyListeners();
  }

  Sale? findById(String id) {
    try {
      return _sales.firstWhere((s) => s.id == id);
    } catch (_) {
      return null;
    }
  }

  void removeSale(String id) {
    _sales.removeWhere((s) => s.id == id);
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
