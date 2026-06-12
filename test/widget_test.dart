import 'package:flutter_test/flutter_test.dart';
import 'package:boutique_manager/main.dart';

void main() {
  testWidgets('App builds and shows dashboard', (WidgetTester tester) async {
    await tester.pumpWidget(const BoutiqueManagerApp());
    expect(find.text('Tableau de bord'), findsAtLeast(1));
    expect(find.text('Accueil'), findsOneWidget);
  });
}
