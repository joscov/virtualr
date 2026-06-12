import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/database_helper.dart';
import 'services/category_service.dart';
import 'services/product_service.dart';
import 'services/sale_service.dart';
import 'screens/dashboard_screen.dart';
import 'screens/products_screen.dart';
import 'screens/categories_screen.dart';
import 'screens/sales_screen.dart';
import 'screens/add_product_dialog.dart';
import 'screens/add_category_dialog.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DatabaseHelper.initialize();

  final categoryService = CategoryService();
  final productService = ProductService();
  final saleService = SaleService();

  await categoryService.loadFromDatabase();
  await productService.loadFromDatabase();
  await saleService.loadFromDatabase();

  runApp(BoutiqueManagerApp(
    categoryService: categoryService,
    productService: productService,
    saleService: saleService,
  ));
}

class BoutiqueManagerApp extends StatelessWidget {
  final CategoryService categoryService;
  final ProductService productService;
  final SaleService saleService;

  const BoutiqueManagerApp({
    super.key,
    required this.categoryService,
    required this.productService,
    required this.saleService,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: categoryService),
        ChangeNotifierProvider.value(value: productService),
        ChangeNotifierProvider.value(value: saleService),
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

  Future<void> _loadSampleData() async {
    if (_sampleDataLoaded) return;
    final categoryService = context.read<CategoryService>();
    final productService = context.read<ProductService>();
    await categoryService.addSampleData();
    final categoryIds =
        categoryService.categories.map((c) => c.id).toList();
    await productService.addSampleData(categoryIds);
    _sampleDataLoaded = true;
  }

  @override
  Widget build(BuildContext context) {
    final categoryService = context.watch<CategoryService>();
    if (categoryService.count > 0) {
      _sampleDataLoaded = true;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_currentIndex]),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          if (!_sampleDataLoaded)
            TextButton.icon(
              onPressed: () async {
                await _loadSampleData();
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
