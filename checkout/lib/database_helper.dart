import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('payment_app.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE products (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        price REAL NOT NULL,
        image TEXT NOT NULL,
        category TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE cart (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        product_id INTEGER NOT NULL,
        quantity INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE credit_cards (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        card_number TEXT NOT NULL,
        valid_until TEXT NOT NULL,
        cvv TEXT NOT NULL,
        card_holder TEXT NOT NULL,
        is_default INTEGER DEFAULT 0
      )
    ''');

    // Seed products using assets/images/*
    await db.insert('products', {
      'name': 'Nike React Infinity',
      'price': 180.00,
      'image': 'assets/images/react-infinity.webp',
      'category': 'Training'
    });
    await db.insert('products', {
      'name': 'Nike Zoom Pegasus',
      'price': 120.00,
      'image': 'assets/images/nike-9531-1520112-1-zoom.webp',
      'category': 'Running'
    });
    await db.insert('products', {
      'name': 'Nike Air Force 1',
      'price': 90.00,
      'image': 'assets/images/Air-Force.webp',
      'category': 'Lifestyle'
    });
    await db.insert('products', {
      'name': 'Nike Blazer Mid',
      'price': 100.00,
      'image': 'assets/images/Nike-Blazermid.webp',
      'category': 'Lifestyle'
    });
    await db.insert('products', {
      'name': 'Jordan Cuatro',
      'price': 160.00,
      'image': 'assets/images/jordan-cuatro.jpg',
      'category': 'Lifestyle'
    });
  }

  // Products
  Future<List<Map<String, dynamic>>> getAllProducts() async {
    final db = await database;
    return await db.query('products');
  }

  // Cart
  Future<int> addToCart(int productId, int quantity) async {
    final db = await database;
    final existing = await db.query('cart', where: 'product_id = ?', whereArgs: [productId]);
    if (existing.isNotEmpty) {
      return await db.update(
        'cart',
        {'quantity': (existing.first['quantity'] as int) + quantity},
        where: 'product_id = ?',
        whereArgs: [productId],
      );
    }
    return await db.insert('cart', {'product_id': productId, 'quantity': quantity});
  }

  Future<List<Map<String, dynamic>>> getCartWithProducts() async {
    final db = await database;
    return await db.rawQuery('''
      SELECT c.id, c.quantity, p.name, p.price, p.image, p.id as product_id
      FROM cart c
      JOIN products p ON c.product_id = p.id
    ''');
  }

  Future<void> clearCart() async {
    final db = await database;
    await db.delete('cart');
  }

  Future<int> removeFromCart(int cartId) async {
    final db = await database;
    return await db.delete('cart', where: 'id = ?', whereArgs: [cartId]);
  }

  Future<void> migrateProductImagesToAssetsImages() async {
    final db = await database;
    final products = await db.query('products');
    for (final p in products) {
      final id = p['id'] as int;
      final name = p['name'] as String;
      String? newPath;
      if (name.contains('React Infinity')) {
        newPath = 'assets/images/react-infinity.webp';
      } else if (name.contains('Pegasus') || name.contains('Zoom')) {
        newPath = 'assets/images/nike-9531-1520112-1-zoom.webp';
      } else if (name.contains('Air Force')) {
        newPath = 'assets/images/Air-Force.webp';
      } else if (name.contains('Blazer')) {
        newPath = 'assets/images/Nike-Blazermid.webp';
      } else if (name.contains('Jordan') || name.contains('Dunk')) {
        newPath = 'assets/images/jordan-cuatro.jpg';
      }
      if (newPath != null && p['image'] != newPath) {
        await db.update('products', {'image': newPath},
            where: 'id = ?', whereArgs: [id]);
      }
    }
  }

  Future<void> updateCartQuantity(int cartId, int quantity) async {
    final db = await database;
    if (quantity <= 0) {
      await db.delete('cart', where: 'id = ?', whereArgs: [cartId]);
      return;
    }
    await db.update('cart', {'quantity': quantity},
        where: 'id = ?', whereArgs: [cartId]);
  }

  // Credit Cards
  Future<int> saveCard(Map<String, dynamic> card) async {
    final db = await database;
    return await db.insert('credit_cards', card);
  }

  Future<List<Map<String, dynamic>>> getSavedCards() async {
    final db = await database;
    return await db.query('credit_cards');
  }

  Future<int> deleteCard(int id) async {
    final db = await database;
    return await db.delete('credit_cards', where: 'id = ?', whereArgs: [id]);
  }

  Future close() async {
    final db = await database;
    db.close();
  }
}
