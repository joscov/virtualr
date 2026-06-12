import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../services/product_service.dart';
import '../services/sale_service.dart';
import '../services/category_service.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final productService = context.watch<ProductService>();
    final saleService = context.watch<SaleService>();
    final categoryService = context.watch<CategoryService>();
    final currencyFormat = NumberFormat.currency(symbol: 'FC ', decimalDigits: 0);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Tableau de bord',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 16),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.5,
            children: [
              _StatCard(
                title: 'Produits',
                value: '${productService.count}',
                icon: Icons.inventory_2,
                color: Colors.blue,
              ),
              _StatCard(
                title: 'Catégories',
                value: '${categoryService.count}',
                icon: Icons.category,
                color: Colors.orange,
              ),
              _StatCard(
                title: 'Ventes',
                value: '${saleService.count}',
                icon: Icons.point_of_sale,
                color: Colors.green,
              ),
              _StatCard(
                title: 'Revenus',
                value: currencyFormat.format(saleService.totalRevenue),
                icon: Icons.attach_money,
                color: Colors.purple,
              ),
            ],
          ),
          const SizedBox(height: 24),
          _InventoryOverview(
            inStock: productService.inStockCount,
            outOfStock: productService.outOfStockCount,
            lowStock: productService.lowStockCount,
            totalValue: currencyFormat.format(productService.totalInventoryValue),
          ),
          const SizedBox(height: 24),
          Text(
            'Ventes récentes',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          if (saleService.sales.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Center(
                  child: Text('Aucune vente enregistrée'),
                ),
              ),
            )
          else
            ...saleService.getRecentSales(limit: 5).map(
                  (sale) => Card(
                    child: ListTile(
                      leading: const CircleAvatar(
                        child: Icon(Icons.receipt),
                      ),
                      title: Text(
                        currencyFormat.format(sale.total),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        '${sale.totalItems} article(s) - ${DateFormat('dd/MM/yyyy HH:mm').format(sale.date)}',
                      ),
                      trailing: sale.customerName != null
                          ? Text(sale.customerName!)
                          : null,
                    ),
                  ),
                ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 8),
            Text(
              value,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
              textAlign: TextAlign.center,
            ),
            Text(
              title,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _InventoryOverview extends StatelessWidget {
  final int inStock;
  final int outOfStock;
  final int lowStock;
  final String totalValue;

  const _InventoryOverview({
    required this.inStock,
    required this.outOfStock,
    required this.lowStock,
    required this.totalValue,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Inventaire',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const Divider(),
            _buildRow('En stock', '$inStock', Colors.green),
            _buildRow('Stock faible', '$lowStock', Colors.orange),
            _buildRow('Rupture', '$outOfStock', Colors.red),
            const Divider(),
            _buildRow('Valeur totale', totalValue, Colors.blue),
          ],
        ),
      ),
    );
  }

  Widget _buildRow(String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Text(label),
            ],
          ),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
