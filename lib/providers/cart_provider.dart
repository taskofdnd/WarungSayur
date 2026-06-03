import 'package:flutter/material.dart';
import '../data/database/sqlite_helper.dart';

class CartProvider with ChangeNotifier {
  final SqliteHelper _dbHelper = SqliteHelper();
  
  List<Map<String, dynamic>> _cartItems = [];
  bool _isLoading = false;

  // Getter untuk diakses oleh halaman UI
  List<Map<String, dynamic>> get cartItems => _cartItems;
  bool get isLoading => _isLoading;

  // Menghitung total barang di keranjang untuk badge ikon melayang
  int get totalItems {
    int total = 0;
    for (var item in _cartItems) {
      total += (item['jumlah'] as int);
    }
    return total;
  }

  // Menghitung total harga belanjaan dalam Rupiah (IDR)
  double get totalHargaIDR {
    double total = 0.0;
    for (var item in _cartItems) {
      total += (item['harga'] as double) * (item['jumlah'] as int);
    }
    return total;
  }

  // ==================== AMBIL DATA DARI SQLITE ====================
  Future<void> muatKeranjang() async {
    _isLoading = true;
    notifyListeners();

    try {
      _cartItems = await _dbHelper.getCartItems();
    } catch (e) {
      debugPrint("Gagal memuat data keranjang SQLite: $e");
    } finally {
      _isLoading = false;
      notifyListeners(); // Memperbarui UI secara reaktif
    }
  }

  // ==================== TAMBAH PRODUK KE KERANJANG ====================
  Future<void> tambahKeKeranjang({
    required String sayurId,
    required String nama,
    required double harga,
    required String gambar,
  }) async {
    // Cek apakah produk tersebut sudah ada di keranjang lokal
    final indeksEksis = _cartItems.indexWhere((item) => item['sayur_id'] == sayurId);

    if (indeksEksis >= 0) {
      // Jika sudah ada, tambahkan jumlahnya (+1)
      int jumlahLama = _cartItems[indeksEksis]['jumlah'];
      await _dbHelper.updateQuantity(sayurId, jumlahLama + 1);
    } else {
      // Jika belum ada, buat entri baris baru
      Map<String, dynamic> itemBaru = {
        'sayur_id': sayurId,
        'nama': nama,
        'harga': harga,
        'jumlah': 1,
        'gambar': gambar,
      };
      await _dbHelper.insertToCart(itemBaru);
    }

    // Refresh data dari SQLite agar state internal sinkron
    await muatKeranjang();
  }

  // ==================== UBAH JUMLAH / QUANTITY BARANG ====================
  Future<void> ubahJumlahBarang(String sayurId, int jumlahBaru) async {
    try {
      // Fungsi di sqlite_helper otomatis menghapus item jika jumlah <= 0
      await _dbHelper.updateQuantity(sayurId, jumlahBaru);
      await muatKeranjang();
    } catch (e) {
      debugPrint("Gagal mengubah kuantitas di SQLite: $e");
    }
  }

  // ==================== KOSONGKAN KERANJANG (RESET) ====================
  Future<void> kosongkanKeranjang() async {
    try {
      await _dbHelper.clearCart();
      _cartItems.clear();
      notifyListeners();
    } catch (e) {
      debugPrint("Gagal membersihkan keranjang SQLite: $e");
    }
  }
}