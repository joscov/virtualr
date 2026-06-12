import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/product.dart';
import '../services/product_service.dart';
import '../services/category_service.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final productService = context.watch<ProductService>();
    final categoryService = context.watch<CategoryService>();
    final currencyFormat = NumberFormat.currency(symbol: 'FC ', decimalDigits: 0);

    final filteredProducts = _searchQuery.isEmpty
        ? productService.products
        : productService.search(_searchQuery);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            decoration: InputDecoration(
              hintText: 'Rechercher un produit...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onChanged: (value) => setState(() => _searchQuery = value),
          ),
        ),
        Expanded(
          child: filteredProducts.isEmpty
              ? const Center(child: Text('Aucun produit trouvé'))
              : ListView.builder(
                  itemCount: filteredProducts.length,
                  itemBuilder: (context, index) {
                    final product = filteredProducts[index];
                    final category =
                        categoryService.findById(product.categoryId);
                    return Card(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 4),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: product.isInStock
                              ? (product.isLowStock
                                  ? Colors.orange
                                  : Colors.green)
                              : Colors.red,
                          child: const Icon(Icons.inventory, color: Colors.white),
                        ),
                        title: Text(product.name),
                        subtitle: Text(
                          '${category?.name ?? "Sans catégorie"} • Qté: ${product.quantity}',
                        ),
                        trailing: Text(
                          currencyFormat.format(product.price),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        onTap: () => _showProductDetails(context, product),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  void _showProductDetails(BuildContext context, Product product) {
    final categoryService = context.read<CategoryService>();
    final category = categoryService.findById(product.categoryId);
    final currencyFormat = NumberFormat.currency(symbol: 'FC ', decimalDigits: 0);

    showModalBottomSheet(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              product.name,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            if (product.description.isNotEmpty)
              Text(product.description),
            const SizedBox(height: 16),
            _detailRow('Prix', currencyFormat.format(product.price)),
            _detailRow('Quantité', '${product.quantity}'),
            _detailRow('Catégorie', category?.name ?? 'Inconnue'),
            _detailRow(
                'Valeur stock', currencyFormat.format(product.totalValue)),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(ctx);
                      _showEditProductDialog(context, product);
                    },
                    icon: const Icon(Icons.edit),
                    label: const Text('Modifier'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      context.read<ProductService>().removeProduct(product.id);
                      Navigator.pop(ctx);
                    },
                    icon: const Icon(Icons.delete),
                    label: const Text('Supprimer'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  void _showEditProductDialog(BuildContext context, Product product) {
    final nameController = TextEditingController(text: product.name);
    final descController = TextEditingController(text: product.description);
    final priceController =
        TextEditingController(text: product.price.toStringAsFixed(0));
    final qtyController =
        TextEditingController(text: product.quantity.toString());

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Modifier le produit'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Nom'),
              ),
              TextField(
                controller: descController,
                decoration: const InputDecoration(labelText: 'Description'),
              ),
              TextField(
                controller: priceController,
                decoration: const InputDecoration(labelText: 'Prix'),
                keyboardType: TextInputType.number,
              ),
              TextField(
                controller: qtyController,
                decoration: const InputDecoration(labelText: 'Quantité'),
                keyboardType: TextInputType.number,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<ProductService>().updateProduct(
                    product.id,
                    name: nameController.text,
                    description: descController.text,
                    price: double.tryParse(priceController.text),
                    quantity: int.tryParse(qtyController.text),
                  );
              Navigator.pop(ctx);
            },
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
  }
}
