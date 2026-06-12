import 'package:flutter_test/flutter_test.dart';
import 'package:boutique_manager/models/sale.dart';
import 'package:boutique_manager/services/sale_service.dart';

void main() {
  late SaleService service;

  SaleItem makeItem({
    String productId = 'p-1',
    String name = 'Item',
    int qty = 1,
    double price = 1000,
  }) =>
      SaleItem(
        productId: productId,
        productName: name,
        quantity: qty,
        unitPrice: price,
      );

  Sale makeSale({
    String? id,
    List<SaleItem>? items,
    DateTime? date,
    String? customerName,
  }) =>
      Sale(
        id: id,
        items: items ?? [makeItem()],
        date: date,
        customerName: customerName,
      );

  setUp(() {
    service = SaleService();
  });

  group('SaleService', () {
    test('starts empty', () {
      expect(service.sales, isEmpty);
      expect(service.count, 0);
      expect(service.totalRevenue, 0.0);
    });

    test('addSale adds a sale', () {
      service.addSale(makeSale());
      expect(service.count, 1);
    });

    test('addSale adds multiple sales', () {
      service.addSale(makeSale());
      service.addSale(makeSale());
      service.addSale(makeSale());
      expect(service.count, 3);
    });

    test('totalRevenue sums all sale totals', () {
      service.addSale(makeSale(items: [makeItem(price: 1000, qty: 2)]));
      service.addSale(makeSale(items: [makeItem(price: 500, qty: 3)]));
      expect(service.totalRevenue, 3500);
    });

    test('findById returns sale when found', () {
      final sale = makeSale(id: 's-1');
      service.addSale(sale);
      expect(service.findById('s-1'), isNotNull);
      expect(service.findById('s-1')!.id, 's-1');
    });

    test('findById returns null when not found', () {
      expect(service.findById('nonexistent'), isNull);
    });

    test('removeSale removes existing sale', () {
      final sale = makeSale(id: 's-1');
      service.addSale(sale);
      service.removeSale('s-1');
      expect(service.count, 0);
    });

    test('removeSale with non-existent id does nothing', () {
      service.addSale(makeSale());
      service.removeSale('nonexistent');
      expect(service.count, 1);
    });

    test('getSalesByDate returns sales for specific date', () {
      final today = DateTime(2024, 6, 1, 10, 30);
      final tomorrow = DateTime(2024, 6, 2, 14, 0);
      service.addSale(makeSale(date: today));
      service.addSale(makeSale(date: today.add(const Duration(hours: 2))));
      service.addSale(makeSale(date: tomorrow));
      final results = service.getSalesByDate(DateTime(2024, 6, 1));
      expect(results.length, 2);
    });

    test('getSalesByDate returns empty for date with no sales', () {
      service.addSale(makeSale(date: DateTime(2024, 6, 1)));
      expect(service.getSalesByDate(DateTime(2024, 6, 2)), isEmpty);
    });

    test('getSalesBetween returns sales in date range', () {
      service.addSale(makeSale(date: DateTime(2024, 6, 1)));
      service.addSale(makeSale(date: DateTime(2024, 6, 5)));
      service.addSale(makeSale(date: DateTime(2024, 6, 10)));
      service.addSale(makeSale(date: DateTime(2024, 6, 15)));
      final results = service.getSalesBetween(
        DateTime(2024, 6, 3),
        DateTime(2024, 6, 12),
      );
      expect(results.length, 2);
    });

    test('getSalesBetween excludes boundary dates', () {
      service.addSale(makeSale(date: DateTime(2024, 6, 1)));
      service.addSale(makeSale(date: DateTime(2024, 6, 10)));
      final results = service.getSalesBetween(
        DateTime(2024, 6, 1),
        DateTime(2024, 6, 10),
      );
      expect(results.length, 0);
    });

    test('getRevenueByDate returns total for a date', () {
      final date = DateTime(2024, 6, 1, 10, 0);
      service.addSale(makeSale(
        date: date,
        items: [makeItem(price: 1000, qty: 2)],
      ));
      service.addSale(makeSale(
        date: date.add(const Duration(hours: 3)),
        items: [makeItem(price: 500, qty: 1)],
      ));
      expect(service.getRevenueByDate(DateTime(2024, 6, 1)), 2500);
    });

    test('getRevenueByDate returns 0 for date with no sales', () {
      expect(service.getRevenueByDate(DateTime(2024, 6, 1)), 0.0);
    });

    test('getRevenueBetween returns total in range', () {
      service.addSale(makeSale(
        date: DateTime(2024, 6, 5),
        items: [makeItem(price: 1000, qty: 1)],
      ));
      service.addSale(makeSale(
        date: DateTime(2024, 6, 8),
        items: [makeItem(price: 2000, qty: 1)],
      ));
      service.addSale(makeSale(
        date: DateTime(2024, 6, 15),
        items: [makeItem(price: 3000, qty: 1)],
      ));
      expect(
        service.getRevenueBetween(DateTime(2024, 6, 3), DateTime(2024, 6, 12)),
        3000,
      );
    });

    test('getRecentSales returns sorted by date descending', () {
      service.addSale(makeSale(id: 'old', date: DateTime(2024, 1, 1)));
      service.addSale(makeSale(id: 'mid', date: DateTime(2024, 6, 1)));
      service.addSale(makeSale(id: 'new', date: DateTime(2024, 12, 1)));
      final recent = service.getRecentSales(limit: 10);
      expect(recent.first.id, 'new');
      expect(recent.last.id, 'old');
    });

    test('getRecentSales respects limit', () {
      for (int i = 0; i < 15; i++) {
        service.addSale(makeSale(date: DateTime(2024, 1, i + 1)));
      }
      expect(service.getRecentSales(limit: 5).length, 5);
    });

    test('getRecentSales returns all when fewer than limit', () {
      service.addSale(makeSale());
      service.addSale(makeSale());
      expect(service.getRecentSales(limit: 10).length, 2);
    });

    test('getRevenueByProduct groups revenue by product name', () {
      service.addSale(makeSale(items: [
        makeItem(name: 'Rice', price: 5000, qty: 2),
        makeItem(name: 'Oil', price: 2500, qty: 1),
      ]));
      service.addSale(makeSale(items: [
        makeItem(name: 'Rice', price: 5000, qty: 1),
      ]));
      final revenue = service.getRevenueByProduct();
      expect(revenue['Rice'], 15000);
      expect(revenue['Oil'], 2500);
    });

    test('getRevenueByProduct returns empty map when no sales', () {
      expect(service.getRevenueByProduct(), isEmpty);
    });

    test('getTotalItemsSold sums all quantities', () {
      service.addSale(makeSale(items: [
        makeItem(qty: 2),
        makeItem(qty: 3),
      ]));
      service.addSale(makeSale(items: [
        makeItem(qty: 1),
      ]));
      expect(service.getTotalItemsSold(), 6);
    });

    test('getTotalItemsSold returns 0 when no sales', () {
      expect(service.getTotalItemsSold(), 0);
    });

    test('sales list is unmodifiable', () {
      service.addSale(makeSale());
      expect(
        () => service.sales.add(makeSale()),
        throwsA(isA<UnsupportedError>()),
      );
    });

    test('notifies listeners on addSale', () {
      int count = 0;
      service.addListener(() => count++);
      service.addSale(makeSale());
      expect(count, 1);
    });

    test('notifies listeners on removeSale', () {
      final sale = makeSale(id: 's-1');
      service.addSale(sale);
      int count = 0;
      service.addListener(() => count++);
      service.removeSale('s-1');
      expect(count, 1);
    });
  });
}
