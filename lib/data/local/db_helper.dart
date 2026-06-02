import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/cart_model.dart';

class DbHelper {
  static final DbHelper _instance = DbHelper._internal();
  factory DbHelper() => _instance;
  DbHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDb();
    return _database!;
  }

  Future<Database> _initDb() async {
    String path = join(await getDatabasesPath(), 'cart.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  void _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE cart(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT,
        price REAL,
        image TEXT,
        quantity INTEGER
      )
    ''');
  }

  Future<int> insertProduct(CartModel cartModel) async {
    Database db = await database;
    return await db.insert('cart', cartModel.toJson());
  }

  Future<List<CartModel>> getAllProducts() async {
    Database db = await database;
    List<Map<String, dynamic>> maps = await db.query('cart');
    return List.generate(maps.length, (i) {
      return CartModel.fromJson(maps[i]);
    });
  }

  Future<int> deleteProduct(int id) async {
    Database db = await database;
    return await db.delete('cart', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> updateQuantity(CartModel cartModel) async {
    Database db = await database;
    return await db.update('cart', cartModel.toJson(),
        where: 'id = ?', whereArgs: [cartModel.id]);
  }
}
