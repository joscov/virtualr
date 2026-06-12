import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:boutique_manager/main.dart';
import 'package:boutique_manager/services/database_helper.dart';
import 'package:boutique_manager/services/category_service.dart';
import 'package:boutique_manager/services/product_service.dart';
import 'package:boutique_manager/services/sale_service.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfiNoIsolate;
  });

  testWidgets('App builds and shows dashboard', (WidgetTester tester) async {
    await DatabaseHelper.close();
    await DatabaseHelper.initializeForTest();

    await tester.pumpWidget(BoutiqueManagerApp(
      categoryService: CategoryService(),
      productService: ProductService(),
      saleService: SaleService(),
    ));
    expect(find.text('Tableau de bord'), findsAtLeast(1));
    expect(find.text('Accueil'), findsOneWidget);

    await DatabaseHelper.close();
  });
}
