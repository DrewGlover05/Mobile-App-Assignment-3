import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'item.dart';
import 'order_plan.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('wing_stop_v2.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    // Create items table
    await db.execute('''
      CREATE TABLE items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        cost REAL NOT NULL
      )
    ''');

    // Create order_plans table
    await db.execute('''
      CREATE TABLE order_plans (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date TEXT NOT NULL,
        target_cost REAL NOT NULL,
        total_cost REAL NOT NULL,
        items_summary TEXT NOT NULL
      )
    ''');

    // Seed 22 items
    final List<Map<String, dynamic>> seedItems = [
      {'name': '6 Piece Classic Wings', 'cost': 9.99},
      {'name': '10 Piece Classic Wings', 'cost': 14.99},
      {'name': '15 Piece Classic Wings', 'cost': 21.99},
      {'name': '8 Piece Boneless Wings', 'cost': 11.49},
      {'name': '12 Piece Boneless Wings', 'cost': 15.99},
      {'name': 'Crispy Tender Combo', 'cost': 12.99},
      {'name': 'Chicken Sandwich', 'cost': 7.99},
      {'name': 'Spicy Chicken Sandwich', 'cost': 8.49},
      {'name': 'Large Seasoned Fries', 'cost': 4.49},
      {'name': 'Medium Seasoned Fries', 'cost': 3.99},
      {'name': 'Small Seasoned Fries', 'cost': 2.99},
      {'name': 'Voodoo Loaded Fries', 'cost': 5.29},
      {'name': 'Buffalo Ranch Fries', 'cost': 5.29},
      {'name': 'Louisiana Voodoo Tender', 'cost': 3.99},
      {'name': 'Veggie Sticks & Ranch', 'cost': 2.49},
      {'name': 'Cajun Fried Corn', 'cost': 3.49},
      {'name': 'Fresh Baked Cookie', 'cost': 1.99},
      {'name': '20 oz Fountain Drink', 'cost': 2.79},
      {'name': '32 oz Fountain Drink', 'cost': 3.29},
      {'name': 'House-made Ranch Dip', 'cost': 0.99},
      {'name': 'Honey Mustard Dip', 'cost': 0.99},
      {'name': 'Blue Cheese Dip', 'cost': 0.99},
    ];

    for (var item in seedItems) {
      await db.insert('items', item);
    }
  }

  // --- ITEM CRUD METHODS ---
  Future<List<Item>> getItems() async {
    final db = await instance.database;
    final maps = await db.query('items', orderBy: 'id ASC');
    return maps.map((map) => Item.fromMap(map)).toList();
  }

  Future<int> insertItem(Item item) async {
    final db = await instance.database;
    return await db.insert('items', item.toMap());
  }

  Future<int> updateItem(Item item) async {
    final db = await instance.database;
    return await db.update(
      'items',
      item.toMap(),
      where: 'id = ?',
      whereArgs: [item.id],
    );
  }

  Future<int> deleteItem(int id) async {
    final db = await instance.database;
    return await db.delete(
      'items',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // --- ORDER PLAN CRUD METHODS ---
  Future<List<OrderPlan>> getOrderPlans() async {
    final db = await instance.database;
    final maps = await db.query('order_plans', orderBy: 'date DESC');
    return maps.map((map) => OrderPlan.fromMap(map)).toList();
  }

  Future<OrderPlan?> getOrderPlanByDate(String date) async {
    final db = await instance.database;
    final maps = await db.query(
      'order_plans',
      where: 'date = ?',
      whereArgs: [date],
    );
    if (maps.isNotEmpty) {
      return OrderPlan.fromMap(maps.first);
    }
    return null;
  }

  Future<int> insertOrderPlan(OrderPlan plan) async {
    final db = await instance.database;
    return await db.insert('order_plans', plan.toMap());
  }

  Future<int> updateOrderPlan(OrderPlan plan) async {
    final db = await instance.database;
    return await db.update(
      'order_plans',
      plan.toMap(),
      where: 'id = ?',
      whereArgs: [plan.id],
    );
  }

  Future<int> deleteOrderPlan(int id) async {
    final db = await instance.database;
    return await db.delete(
      'order_plans',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
