import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../../models/order_model.dart';
import '../../models/user_model.dart';


class SqliteHelper {
  static final SqliteHelper _instance = SqliteHelper._internal();
  static Database? _database;

  factory SqliteHelper() => _instance;

  SqliteHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'sayurfresh.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  // Membuat tabel-tabel utama untuk menampung data riil aplikasi
  Future<void> _onCreate(Database db, int version) async {
    // 1. Tabel Keranjang Belanja (S001, S002, dll)
    await db.execute('''
      CREATE TABLE cart (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        sayur_id TEXT UNIQUE,
        nama TEXT,
        harga REAL,
        jumlah INTEGER,
        gambar TEXT
      )
    ''');

    // 2. Tabel Riwayat Pesanan Riil (Menampung LBS & Konversi Mata Uang)
    await db.execute('''
      CREATE TABLE orders (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        order_id TEXT,
        tanggal TEXT,
        total_harga_idr REAL,
        total_harga_usd REAL,
        metode_pembayaran TEXT,
        koordinat_lbs TEXT,
        detail_items TEXT
      )
    ''');

    // 3. Tabel Profil Pengguna Riil (Menampung Path Kamera & Status Biometrik)
    await db.execute('''
      CREATE TABLE user_profile (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT,
        email TEXT,
        path_foto_profil TEXT,
        is_biometric_enabled INTEGER
      )
    ''');
  }

  // ==================== FUNGSI UNTUK MODUL KERANJANG (CART) ====================
  
  Future<List<Map<String, dynamic>>> getCartItems() async {
    final db = await database;
    return await db.query('cart');
  }

  Future<void> insertToCart(Map<String, dynamic> item) async {
    final db = await database;
    await db.insert(
      'cart',
      item,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> updateQuantity(String sayurId, int jumlahBaru) async {
    final db = await database;
    if (jumlahBaru <= 0) {
      await db.delete('cart', where: 'sayur_id = ?', whereArgs: [sayurId]);
    } else {
      await db.update(
        'cart',
        {'jumlah': jumlahBaru},
        where: 'sayur_id = ?',
        whereArgs: [sayurId],
      );
    }
  }

  Future<void> clearCart() async {
    final db = await database;
    await db.delete('cart');
  }

  // ==================== FUNGSI UNTUK DATA PESANAN RIIL (ORDERS) ====================

  // Menyimpan data pesanan nyata dari OrderModel ke SQLite
  Future<int> insertOrder(OrderModel order) async {
    final db = await database;
    return await db.insert('orders', order.toMap());
  }

  // Mengambil daftar riwayat pesanan nyata dari SQLite untuk ditampilkan di UI History
  Future<List<OrderModel>> getAllOrders() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('orders', orderBy: 'id DESC');
    return List.generate(maps.length, (i) {
      return OrderModel.fromMap(maps[i]);
    });
  }

  // ==================== FUNGSI UNTUK DATA PENGGUNA RIIL (USER) ====================

  // Menyimpan atau memperbarui profil user nyata (termasuk foto dari kamera)
  Future<void> saveUserProfile(UserModel user) async {
    final db = await database;
    // Hapus profil lama terlebih dahulu agar data user selalu tunggal
    await db.delete('user_profile');
    await db.insert('user_profile', user.toMap());
  }

  // Mengambil data pengguna aktif dari SQLite
  Future<UserModel?> getUserProfile() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('user_profile', limit: 1);
    if (maps.isEmpty) return null;
    return UserModel.fromMap(maps.first);
  }
}