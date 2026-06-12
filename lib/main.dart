import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/category_service.dart';
import 'services/product_service.dart';
import 'services/sale_service.dart';
import 'screens/dashboard_screen.dart';
import 'screens/products_screen.dart';
import 'screens/categories_screen.dart';
import 'screens/sales_screen.dart';
import 'screens/add_product_dialog.dart';
import 'screens/add_category_dialog.dart';

void main() {
  runApp(const BoutiqueManagerApp());
}

class BoutiqueManagerApp extends StatelessWidget {
  const BoutiqueManagerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CategoryService()),
        ChangeNotifierProvider(create: (_) => ProductService()),
        ChangeNotifierProvider(create: (_) => SaleService()),
      ],
      child: MaterialApp(
        title: 'Boutique Manager',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
          useMaterial3: true,
        ),
        home: const HomeScreen(),
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  bool _sampleDataLoaded = false;

  final _screens = const [
    DashboardScreen(),
    ProductsScreen(),
    CategoriesScreen(),
    SalesScreen(),
  ];

  final _titles = const [
    'Tableau de bord',
    'Produits',
    'Catégories',
    'Ventes',
  ];

  void _loadSampleData() {
    if (_sampleDataLoaded) return;
    final categoryService = context.read<CategoryService>();
    final productService = context.read<ProductService>();
    categoryService.addSampleData();
    final categoryIds =
        categoryService.categories.map((c) => c.id).toList();
    productService.addSampleData(categoryIds);
    _sampleDataLoaded = true;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_currentIndex]),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          if (!_sampleDataLoaded)
            TextButton.icon(
              onPressed: () {
                _loadSampleData();
                setState(() {});
              },
              icon: const Icon(Icons.data_array),
              label: const Text('Données démo'),
            ),
        ],
      ),
      body: _screens[_currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) =>
            setState(() => _currentIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard),
            label: 'Accueil',
          ),
          NavigationDestination(
            icon: Icon(Icons.inventory_2),
            label: 'Produits',
          ),
          NavigationDestination(
            icon: Icon(Icons.category),
            label: 'Catégories',
          ),
          NavigationDestination(
            icon: Icon(Icons.point_of_sale),
            label: 'Ventes',
          ),
        ],
      ),
      floatingActionButton: _buildFab(),
    );
  }

  Widget? _buildFab() {
    switch (_currentIndex) {
      case 1:
        return FloatingActionButton(
          onPressed: () => showDialog(
            context: context,
            builder: (_) => ChangeNotifierProvider.value(
              value: context.read<CategoryService>(),
              child: ChangeNotifierProvider.value(
                value: context.read<ProductService>(),
                child: const AddProductDialog(),
              ),
            ),
          ),
          child: const Icon(Icons.add),
        );
      case 2:
        return FloatingActionButton(
          onPressed: () => showDialog(
            context: context,
            builder: (_) => ChangeNotifierProvider.value(
              value: context.read<CategoryService>(),
              child: const AddCategoryDialog(),
            ),
          ),
          child: const Icon(Icons.add),
        );
      case 3:
        return FloatingActionButton(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => MultiProvider(
                providers: [
                  ChangeNotifierProvider.value(
                    value: context.read<ProductService>(),
                  ),
                  ChangeNotifierProvider.value(
                    value: context.read<SaleService>(),
                  ),
                ],
                child: const NewSaleScreen(),
              ),
            ),
          ),
          child: const Icon(Icons.add),
        );
      default:
        return null;
    }
  }
}
