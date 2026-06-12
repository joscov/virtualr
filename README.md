# Boutique Manager

Application Flutter pour la gestion d'une boutique de divers.

## Fonctionnalités

- **Tableau de bord** : Vue d'ensemble des statistiques (produits, catégories, ventes, revenus)
- **Gestion des produits** : Ajouter, modifier, supprimer des produits avec prix et stock
- **Gestion des catégories** : Organiser les produits par catégorie
- **Gestion des ventes** : Enregistrer les ventes avec panier et suivi des clients
- **Gestion de l'inventaire** : Suivi du stock avec alertes de stock faible

## Architecture

```
lib/
├── models/          # Modèles de données
│   ├── category.dart
│   ├── product.dart
│   └── sale.dart
├── services/        # Logique métier (ChangeNotifier providers)
│   ├── category_service.dart
│   ├── product_service.dart
│   └── sale_service.dart
├── screens/         # Écrans de l'application
│   ├── dashboard_screen.dart
│   ├── products_screen.dart
│   ├── categories_screen.dart
│   ├── sales_screen.dart
│   ├── add_product_dialog.dart
│   └── add_category_dialog.dart
└── main.dart        # Point d'entrée
```

## Démarrage

```bash
flutter pub get
flutter run
```

## Tests

```bash
flutter test
```

## Technologies

- Flutter 3.x
- Provider (state management)
- Material Design 3
