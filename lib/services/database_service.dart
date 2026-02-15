import 'package:sqlite3/sqlite3.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import '../models/user.dart';
import '../models/product.dart';
import '../models/transaction.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final path = join(directory.path, 'cafeteria.db');
      print('Database path: $path');
      final db = sqlite3.open(path);
      print('Database opened successfully');

      // Enable foreign key support
      db.execute('PRAGMA foreign_keys = ON;');
      print('Foreign keys enabled');

      // Create tables if they don't exist
      await _onCreate(db);
      print('Tables created');
      return db;
    } catch (e) {
      print('Error initializing database: $e');
      rethrow;
    }
  }

  Future<void> _onCreate(Database db) async {
    db.execute('''
      CREATE TABLE IF NOT EXISTS users (
        id TEXT PRIMARY KEY,
        password TEXT,
        role TEXT,
        balance REAL
      )
    ''');
    // Insert default user

    db.execute('''
      CREATE TABLE IF NOT EXISTS products (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT,
        price REAL,
        stock INTEGER
      )
    ''');
    db.execute('''
      CREATE TABLE IF NOT EXISTS transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id TEXT,
        type TEXT,
        amount REAL,
        sale_id TEXT,
        product_id INTEGER,
        timestamp TEXT
      )
    ''');

    // Insert default users only if the users table is empty
    final userCount =
        db.select('SELECT COUNT(*) AS count FROM users').first['count'] as int;
    if (userCount == 0) {
      await _insertInitialUsers(db);
    }
  }

  Future<void> _insertInitialUsers(Database db) async {
    db.execute('''
      INSERT INTO users (id, password, role, balance)
      VALUES (?, ?, ?, ?)
    ''', ['22234103211', 'avijitbarua', 'student', 1000.0]);
    print('Inserted student user');

    db.execute('''
      INSERT INTO users (id, password, role, balance)
      VALUES (?, ?, ?, ?)
    ''', ['Cafeteria', 'Cafeteria', 'Cafeteria', 0.0]);
    print('Inserted Cafeteria user');
  }

  Future<void> insertUser(User user) async {
    final db = await database;
    final stmt = db.prepare('''
      INSERT INTO users (id, password, role, balance)
      VALUES (?, ?, ?, ?)
    ''');
    stmt.execute([user.id, user.password, user.role, user.balance]);
    stmt.dispose();
  }

  Future<User?> getUser(String id) async {
    final db = await database;
    final results = db.select('SELECT * FROM users WHERE id = ?', [id]);
    if (results.isNotEmpty) {
      return User.fromMap(results.first);
    }
    return null;
  }

  Future<void> updateUser(User user) async {
    final db = await database;
    final stmt = db.prepare('''
      UPDATE users
      SET password = ?, role = ?, balance = ?
      WHERE id = ?
    ''');
    stmt.execute([user.password, user.role, user.balance, user.id]);
    stmt.dispose();
  }

  Future<void> insertProduct(Product product) async {
    final db = await database;
    final stmt = db.prepare('''
    INSERT INTO products (name, price, stock)
    VALUES (?, ?, ?)
  ''');
    stmt.execute([product.name, product.price, product.stock]);
    stmt.dispose();
  }

  Future<List<Product>> getProducts() async {
    final db = await database;
    final results = db.select('SELECT * FROM products');
    return results.map((row) => Product.fromMap(row)).toList();
  }

  Future<void> updateProduct(Product product) async {
    final db = await database;
    final stmt = db.prepare('''
      UPDATE products
      SET name = ?, price = ?, stock = ?
      WHERE id = ?
    ''');
    stmt.execute([product.name, product.price, product.stock, product.id]);
    stmt.dispose();
  }

  Future<void> deleteProduct(int id) async {
    final db = await database;
    final stmt = db.prepare('DELETE FROM products WHERE id = ?');
    stmt.execute([id]);
    stmt.dispose();
  }

  Future<void> insertTransaction(Transaction transaction) async {
    final db = await database;
    final stmt = db.prepare('''
      INSERT INTO transactions (user_id, type, amount, product_id, sale_id, timestamp)
      VALUES (?, ?, ?, ?, ?, ?)
    ''');
    stmt.execute([
      transaction.userId,
      transaction.type,
      transaction.amount,
      transaction.productId,
      transaction.saleId,
      transaction.timestamp
    ]);
    stmt.dispose();
  }

  Future<List<Transaction>> getTransactions(String userId) async {
    final db = await database;
    final results =
        db.select('SELECT * FROM transactions WHERE user_id = ? and sale_id != ? order by timestamp desc', [userId,'cafeteria']);
    return results.map((row) => Transaction.fromMap(row)).toList();
  }

  Future<List<Transaction>> getCafeteriaTransactions(String userId) async {
    final db = await database;
    final results =
    db.select('SELECT * FROM transactions WHERE sale_id == ? order by timestamp desc', [userId]);
    return results.map((row) => Transaction.fromMap(row)).toList();
  }

  Future<double> getTotalSalesAmount() async {
    final db = await database;
    final result = db.select(
        'SELECT SUM(amount) as total FROM transactions WHERE type = ?',
        ['sale']);
    return result.isNotEmpty ? result.first['total'] ?? 0.0 : 0.0;
  }

  // Clean up database when done
  void dispose() {
    _database?.dispose();
    _database = null;
  }
}
