import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:boutique_manager/models/sale.dart';
import 'package:boutique_manager/services/sale_service.dart';
import 'package:boutique_manager/services/database_helper.dart';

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

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfiNoIsolate;
  });

  setUp(() async {
    await DatabaseHelper.close();
    await DatabaseHelper.initializeForTest();
    service = SaleService();
  });

  tearDown(() async {
    await DatabaseHelper.close();
  });

  group('SaleService', () {
    test('starts empty', () {
      expect(service.sales, isEmpty);
      expect(service.count, 0);
      expect(service.totalRevenue, 0.0);
    });

    test('addSale adds a sale', () async {
      await service.addSale(makeSale());
      expect(service.count, 1);
    });

    test('addSale adds multiple sales', () async {
      await service.addSale(makeSale());
      await service.addSale(makeSale());
      await service.addSale(makeSale());
      expect(service.count, 3);
    });

    test('totalRevenue sums all sale totals', () async {
      await service.addSale(makeSale(items: [makeItem(price: 1000, qty: 2)]));
      await service.addSale(makeSale(items: [makeItem(price: 500, qty: 3)]));
      expect(service.totalRevenue, 3500);
    });

    test('findById returns sale when found', () async {
      final sale = makeSale(id: 's-1');
      await service.addSale(sale);
      expect(service.findById('s-1'), isNotNull);
      expect(service.findById('s-1')!.id, 's-1');
    });

    test('findById returns null when not found', () {
      expect(service.findById('nonexistent'), isNull);
    });

    test('removeSale removes existing sale', () async {
      final sale = makeSale(id: 's-1');
      await service.addSale(sale);
      await service.removeSale('s-1');
      expect(service.count, 0);
    });

    test('removeSale with non-existent id does nothing', () async {
      await service.addSale(makeSale());
      await service.removeSale('nonexistent');
      expect(service.count, 1);
    });

    test('getSalesByDate returns sales for specific date', () async {
      final today = DateTime(2024, 6, 1, 10, 30);
      final tomorrow = DateTime(2024, 6, 2, 14, 0);
      await service.addSale(makeSale(date: today));
      await service.addSale(makeSale(date: today.add(const Duration(hours: 2))));
      await service.addSale(makeSale(date: tomorrow));
      final results = service.getSalesByDate(DateTime(2024, 6, 1));
      expect(results.length, 2);
    });

    test('getSalesByDate returns empty for date with no sales', () async {
      await service.addSale(makeSale(date: DateTime(2024, 6, 1)));
      expect(service.getSalesByDate(DateTime(2024, 6, 2)), isEmpty);
    });

    test('getSalesBetween returns sales in date range', () async {
      await service.addSale(makeSale(date: DateTime(2024, 6, 1)));
      await service.addSale(makeSale(date: DateTime(2024, 6, 5)));
      await service.addSale(makeSale(date: DateTime(2024, 6, 10)));
      await service.addSale(makeSale(date: DateTime(2024, 6, 15)));
      final results = service.getSalesBetween(
        DateTime(2024, 6, 3),
        DateTime(2024, 6, 12),
      );
      expect(results.length, 2);
    });

    test('getSalesBetween excludes boundary dates', () async {
      await service.addSale(makeSale(date: DateTime(2024, 6, 1)));
      await service.addSale(makeSale(date: DateTime(2024, 6, 10)));
      final results = service.getSalesBetween(
        DateTime(2024, 6, 1),
        DateTime(2024, 6, 10),
      );
      expect(results.length, 0);
    });

    test('getRevenueByDate returns total for a date', () async {
      final date = DateTime(2024, 6, 1, 10, 0);
      await service.addSale(makeSale(
        date: date,
        items: [makeItem(price: 1000, qty: 2)],
      ));
      await service.addSale(makeSale(
        date: date.add(const Duration(hours: 3)),
        items: [makeItem(price: 500, qty: 1)],
      ));
      expect(service.getRevenueByDate(DateTime(2024, 6, 1)), 2500);
    });

    test('getRevenueByDate returns 0 for date with no sales', () {
      expect(service.getRevenueByDate(DateTime(2024, 6, 1)), 0.0);
    });

    test('getRevenueBetween returns total in range', () async {
      await service.addSale(makeSale(
        date: DateTime(2024, 6, 5),
        items: [makeItem(price: 1000, qty: 1)],
      ));
      await service.addSale(makeSale(
        date: DateTime(2024, 6, 8),
        items: [makeItem(price: 2000, qty: 1)],
      ));
      await service.addSale(makeSale(
        date: DateTime(2024, 6, 15),
        items: [makeItem(price: 3000, qty: 1)],
      ));
      expect(
        service.getRevenueBetween(DateTime(2024, 6, 3), DateTime(2024, 6, 12)),
        3000,
      );
    });

    test('getRecentSales returns sorted by date descending', () async {
      await service.addSale(makeSale(id: 'old', date: DateTime(2024, 1, 1)));
      await service.addSale(makeSale(id: 'mid', date: DateTime(2024, 6, 1)));
      await service.addSale(makeSale(id: 'new', date: DateTime(2024, 12, 1)));
      final recent = service.getRecentSales(limit: 10);
      expect(recent.first.id, 'new');
      expect(recent.last.id, 'old');
    });

    test('getRecentSales respects limit', () async {
      for (int i = 0; i < 15; i++) {
        await service.addSale(makeSale(date: DateTime(2024, 1, i + 1)));
      }
      expect(service.getRecentSales(limit: 5).length, 5);
    });

    test('getRecentSales returns all when fewer than limit', () async {
      await service.addSale(makeSale());
      await service.addSale(makeSale());
      expect(service.getRecentSales(limit: 10).length, 2);
    });

    test('getRevenueByProduct groups revenue by product name', () async {
      await service.addSale(makeSale(items: [
        makeItem(name: 'Rice', price: 5000, qty: 2),
        makeItem(name: 'Oil', price: 2500, qty: 1),
      ]));
      await service.addSale(makeSale(items: [
        makeItem(name: 'Rice', price: 5000, qty: 1),
      ]));
      final revenue = service.getRevenueByProduct();
      expect(revenue['Rice'], 15000);
      expect(revenue['Oil'], 2500);
    });

    test('getRevenueByProduct returns empty map when no sales', () {
      expect(service.getRevenueByProduct(), isEmpty);
    });

    test('getTotalItemsSold sums all quantities', () async {
      await service.addSale(makeSale(items: [
        makeItem(qty: 2),
        makeItem(qty: 3),
      ]));
      await service.addSale(makeSale(items: [
        makeItem(qty: 1),
      ]));
      expect(service.getTotalItemsSold(), 6);
    });

    test('getTotalItemsSold returns 0 when no sales', () {
      expect(service.getTotalItemsSold(), 0);
    });

    test('sales list is unmodifiable', () async {
      await service.addSale(makeSale());
      expect(
        () => service.sales.add(makeSale()),
        throwsA(isA<UnsupportedError>()),
      );
    });

    test('notifies listeners on addSale', () async {
      int count = 0;
      service.addListener(() => count++);
      await service.addSale(makeSale());
      expect(count, 1);
    });

    test('notifies listeners on removeSale', () async {
      final sale = makeSale(id: 's-1');
      await service.addSale(sale);
      int count = 0;
      service.addListener(() => count++);
      await service.removeSale('s-1');
      expect(count, 1);
    });

    test('loadFromDatabase restores persisted sales', () async {
      await service.addSale(makeSale(
        id: 's-1',
        items: [makeItem(name: 'Rice', price: 5000, qty: 2)],
        customerName: 'Client Test',
      ));
      final newService = SaleService();
      await newService.loadFromDatabase();
      expect(newService.count, 1);
      expect(newService.findById('s-1'), isNotNull);
      expect(newService.findById('s-1')!.customerName, 'Client Test');
      expect(newService.findById('s-1')!.items.first.productName, 'Rice');
    });
  });
}
