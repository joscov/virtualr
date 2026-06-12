import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/sale.dart';
import '../services/sale_service.dart';
import '../services/product_service.dart';

class SalesScreen extends StatelessWidget {
  const SalesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final saleService = context.watch<SaleService>();
    final currencyFormat = NumberFormat.currency(symbol: 'FC ', decimalDigits: 0);

    if (saleService.sales.isEmpty) {
      return const Center(child: Text('Aucune vente enregistrée'));
    }

    final sortedSales = saleService.getRecentSales(limit: 100);

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: sortedSales.length,
      itemBuilder: (context, index) {
        final sale = sortedSales[index];
        return Card(
          child: ExpansionTile(
            leading: const CircleAvatar(
              child: Icon(Icons.receipt_long),
            ),
            title: Text(
              currencyFormat.format(sale.total),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              DateFormat('dd/MM/yyyy HH:mm').format(sale.date),
            ),
            trailing: sale.customerName != null
                ? Chip(label: Text(sale.customerName!))
                : null,
            children: sale.items
                .map(
                  (item) => ListTile(
                    dense: true,
                    title: Text(item.productName),
                    subtitle: Text(
                      '${item.quantity} x ${currencyFormat.format(item.unitPrice)}',
                    ),
                    trailing: Text(
                      currencyFormat.format(item.subtotal),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                )
                .toList(),
          ),
        );
      },
    );
  }
}

class NewSaleScreen extends StatefulWidget {
  const NewSaleScreen({super.key});

  @override
  State<NewSaleScreen> createState() => _NewSaleScreenState();
}

class _NewSaleScreenState extends State<NewSaleScreen> {
  final List<SaleItem> _cartItems = [];
  final _customerController = TextEditingController();

  @override
  void dispose() {
    _customerController.dispose();
    super.dispose();
  }

  double get _cartTotal =>
      _cartItems.fold(0.0, (sum, item) => sum + item.subtotal);

  @override
  Widget build(BuildContext context) {
    final productService = context.watch<ProductService>();
    final currencyFormat = NumberFormat.currency(symbol: 'FC ', decimalDigits: 0);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Nouvelle vente'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _customerController,
              decoration: InputDecoration(
                labelText: 'Nom du client (optionnel)',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          Expanded(
            child: Row(
              children: [
                Expanded(
                  flex: 3,
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    itemCount: productService.products.length,
                    itemBuilder: (context, index) {
                      final product = productService.products[index];
                      return Card(
                        child: ListTile(
                          title: Text(product.name),
                          subtitle: Text(
                            '${currencyFormat.format(product.price)} • Stock: ${product.quantity}',
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.add_shopping_cart),
                            onPressed: product.isInStock
                                ? () => _addToCart(product.id,
                                    product.name, product.price)
                                : null,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Card(
                    margin: const EdgeInsets.all(8),
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(12),
                          child: Text(
                            'Panier',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        const Divider(height: 1),
                        Expanded(
                          child: _cartItems.isEmpty
                              ? const Center(child: Text('Panier vide'))
                              : ListView.builder(
                                  itemCount: _cartItems.length,
                                  itemBuilder: (context, index) {
                                    final item = _cartItems[index];
                                    return ListTile(
                                      dense: true,
                                      title: Text(item.productName),
                                      subtitle: Text(
                                          '${item.quantity} x ${currencyFormat.format(item.unitPrice)}'),
                                      trailing: IconButton(
                                        icon: const Icon(Icons.remove_circle,
                                            color: Colors.red, size: 20),
                                        onPressed: () =>
                                            _removeFromCart(index),
                                      ),
                                    );
                                  },
                                ),
                        ),
                        const Divider(height: 1),
                        Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text('Total:',
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16)),
                                  Text(currencyFormat.format(_cartTotal),
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16)),
                                ],
                              ),
                              const SizedBox(height: 8),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: _cartItems.isNotEmpty
                                      ? () => _completeSale(context)
                                      : null,
                                  child: const Text('Valider la vente'),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _addToCart(String productId, String name, double price) {
    setState(() {
      final existingIndex =
          _cartItems.indexWhere((i) => i.productId == productId);
      if (existingIndex != -1) {
        final existing = _cartItems[existingIndex];
        _cartItems[existingIndex] = SaleItem(
          productId: productId,
          productName: name,
          quantity: existing.quantity + 1,
          unitPrice: price,
        );
      } else {
        _cartItems.add(SaleItem(
          productId: productId,
          productName: name,
          quantity: 1,
          unitPrice: price,
        ));
      }
    });
  }

  void _removeFromCart(int index) {
    setState(() {
      _cartItems.removeAt(index);
    });
  }

  Future<void> _completeSale(BuildContext ctx) async {
    final productService = ctx.read<ProductService>();
    final saleService = ctx.read<SaleService>();

    for (final item in _cartItems) {
      await productService.reduceStock(item.productId, item.quantity);
    }

    final sale = Sale(
      items: List.from(_cartItems),
      customerName: _customerController.text.isNotEmpty
          ? _customerController.text
          : null,
    );
    await saleService.addSale(sale);

    if (!mounted) return;
    // ignore: use_build_context_synchronously
    ScaffoldMessenger.of(ctx).showSnackBar(
      const SnackBar(content: Text('Vente enregistrée avec succès!')),
    );
    // ignore: use_build_context_synchronously
    Navigator.pop(ctx);
  }
}
