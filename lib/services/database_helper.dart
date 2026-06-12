import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:path/path.dart' as p;
import 'dart:convert';

class DatabaseHelper {
  static Database? _database;
  static bool _useInMemory = false;

  static Future<void> initialize() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    _useInMemory = false;
  }

  static Future<void> initializeForTest() async {
    _useInMemory = true;
    _database = await databaseFactory.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: _createTables,
      ),
    );
  }

  static Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _openDatabase();
    return _database!;
  }

  static Future<Database> _openDatabase() async {
    if (_useInMemory) {
      return databaseFactory.openDatabase(
        inMemoryDatabasePath,
        options: OpenDatabaseOptions(
          version: 1,
          onCreate: _createTables,
        ),
      );
    }
    final dbPath = await databaseFactory.getDatabasesPath();
    final path = p.join(dbPath, 'boutique_manager.db');
    return databaseFactory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: _createTables,
      ),
    );
  }

  static Future<void> _createTables(Database db, int version) async {
    await db.execute('''
      CREATE TABLE categories (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        description TEXT NOT NULL DEFAULT '',
        createdAt TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE products (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        description TEXT NOT NULL DEFAULT '',
        price REAL NOT NULL,
        quantity INTEGER NOT NULL DEFAULT 0,
        categoryId TEXT NOT NULL,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL,
        FOREIGN KEY (categoryId) REFERENCES categories(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE sales (
        id TEXT PRIMARY KEY,
        items TEXT NOT NULL,
        date TEXT NOT NULL,
        customerName TEXT
      )
    ''');
  }

  // --- Category operations ---

  static Future<List<Map<String, dynamic>>> getCategories() async {
    final db = await database;
    return db.query('categories', orderBy: 'createdAt ASC');
  }

  static Future<void> insertCategory(Map<String, dynamic> category) async {
    final db = await database;
    await db.insert('categories', category,
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  static Future<void> updateCategory(
      String id, Map<String, dynamic> values) async {
    final db = await database;
    await db.update('categories', values, where: 'id = ?', whereArgs: [id]);
  }

  static Future<void> deleteCategory(String id) async {
    final db = await database;
    await db.delete('categories', where: 'id = ?', whereArgs: [id]);
  }

  // --- Product operations ---

  static Future<List<Map<String, dynamic>>> getProducts() async {
    final db = await database;
    return db.query('products', orderBy: 'createdAt ASC');
  }

  static Future<void> insertProduct(Map<String, dynamic> product) async {
    final db = await database;
    await db.insert('products', product,
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  static Future<void> updateProduct(
      String id, Map<String, dynamic> values) async {
    final db = await database;
    await db.update('products', values, where: 'id = ?', whereArgs: [id]);
  }

  static Future<void> deleteProduct(String id) async {
    final db = await database;
    await db.delete('products', where: 'id = ?', whereArgs: [id]);
  }

  // --- Sale operations ---

  static Future<List<Map<String, dynamic>>> getSales() async {
    final db = await database;
    return db.query('sales', orderBy: 'date DESC');
  }

  static Future<void> insertSale(Map<String, dynamic> sale) async {
    final db = await database;
    final saleRow = {
      'id': sale['id'],
      'items': jsonEncode(sale['items']),
      'date': sale['date'],
      'customerName': sale['customerName'],
    };
    await db.insert('sales', saleRow,
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  static Future<void> deleteSale(String id) async {
    final db = await database;
    await db.delete('sales', where: 'id = ?', whereArgs: [id]);
  }

  static Future<void> close() async {
    final db = _database;
    if (db != null) {
      await db.close();
      _database = null;
    }
  }
}
