import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../../data/database/sqlite_helper.dart';

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final SqliteHelper _dbHelper = SqliteHelper();
  List<Map<String, dynamic>> _cartItems = [];
  double _totalHargaIDR = 0;
  
  // Variabel untuk Fitur LBS
  String _lokasiKoordinat = "Belum mengambil lokasi";
  bool _isGpsLoading = false;

  // Variabel untuk Kurs Konversi (Simulasi Kurs Tetap: 1 USD = Rp 16.000)
  final double _kursUSD = 16000;

  @override
  void initState() {
    super.initState();
    _refreshCartData();
  }

  // Mengambil data terupdate dari SQLite database
  Future<void> _refreshCartData() async {
    final data = await _dbHelper.getCartItems();
    double total = 0;
    for (var item in data) {
      total += (item['harga'] as double) * (item['jumlah'] as int);
    }

    setState(() {
      _cartItems = data;
      _totalHargaIDR = total;
    });
  }

  // Mengubah jumlah item (+ atau -) di SQLite
  void _ubahKuantitas(String sayurId, int jumlahBaru) async {
    await _dbHelper.updateQuantity(sayurId, jumlahBaru);
    _refreshCartData(); // Refresh tampilan
  }

  // Fitur LBS: Mengambil Garis Lintang & Bujur dari GPS HP
  Future<void> _ambilLokasiLBS() async {
    setState(() {
      _isGpsLoading = true;
    });

    try {
      // Cek apakah layanan lokasi aktif
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() => _lokasiKoordinat = "GPS HP kamu mati.");
        return;
      }

      // Cek izin akses lokasi
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          setState(() => _lokasiKoordinat = "Izin lokasi ditolak.");
          return;
        }
      }

      // Ambil posisi koordinat terkini
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high
      );

      setState(() {
        _lokasiKoordinat = "Lat: ${position.latitude.toStringAsFixed(4)}, Long: ${position.longitude.toStringAsFixed(4)}";
      });
    } catch (e) {
      setState(() {
        _lokasiKoordinat = "Gagal mendapatkan koordinat.";
      });
    } finally {
      setState(() {
        _isGpsLoading = false;
      });
    }
  }

  // Simulasi Aksi Checkout Selesai
  void _prosesCheckout() async {
    if (_cartItems.isEmpty) return;
    
    // Kosongkan keranjang di SQLite setelah belanja sukses
    await _dbHelper.clearCart();
    _refreshCartData();

    if (!mounted) return;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.check_circle, color: Colors.green, size: 50),
        title: const Text("Checkout Sukses!"),
        content: Text("Pesanan Anda sedang dipersiapkan dan akan dikirim ke koordinat:\n$_lokasiKoordinat"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK", style: TextStyle(color: Colors.green)),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Menghitung Konversi Mata Uang Terpadu ke USD
    double totalHargaUSD = _totalHargaIDR / _kursUSD;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Keranjang Belanja"),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: _cartItems.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.shopping_cart_outlined, size: 80, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text("Keranjang belanja kosong", style: TextStyle(fontSize: 16, color: Colors.grey[600], fontWeight: FontWeight.bold)),
                ],
              ),
            )
          : Column(
              children: [
                // 1. BAGIAN DAFTAR ITEM (SQLITE)
                Expanded(
                  child: ListView.builder(
                    itemCount: _cartItems.length,
                    itemBuilder: (context, index) {
                      final item = _cartItems[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        child: ListTile(
                          leading: Image.network(item['gambar'], width: 40, errorBuilder: (context, e, s) => const Icon(Icons.gite)),
                          title: Text(item['nama'], style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text("Rp ${(item['harga'] * item['jumlah']).toStringAsFixed(0)}"),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.remove_circle_outline, color: Colors.red),
                                onPressed: () => _ubahKuantitas(item['sayur_id'], item['jumlah'] - 1),
                              ),
                              Text("${item['jumlah']}", style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                              IconButton(
                                icon: const Icon(Icons.add_circle_outline, color: Colors.green),
                                onPressed: () => _ubahKuantitas(item['sayur_id'], item['jumlah'] + 1),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),

                // 2. BAGIAN FITUR LBS (TRACKING LOKASI)
                Container(
                  padding: const EdgeInsets.all(16),
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.blue[50],
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.blue[200]!),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.location_on, color: Colors.blue),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text("Lokasi Pengiriman (LBS):", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                            Text(_lokasiKoordinat, style: const TextStyle(fontSize: 12, fontFamily: 'monospace')),
                          ],
                        ),
                      ),
                      _isGpsLoading
                          ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2))
                          : ElevatedButton(
                              onPressed: _ambilLokasiLBS,
                              style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, padding: const EdgeInsets.symmetric(horizontal: 8)),
                              child: const Text("Pin GPS", style: TextStyle(fontSize: 11, color: Colors.white)),
                            ),
                    ],
                  ),
                ),

                // 3. BAGIAN TOTAL + KONVERSI MATA UANG + TOMBOL ACTION
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.3), blurRadius: 10, spreadRadius: 2)],
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text("Total Belanja (IDR):", style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                          Text("Rp ${_totalHargaIDR.toStringAsFixed(0)}", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green)),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text("Setara Konversi (USD):", style: TextStyle(fontSize: 13, color: Colors.grey)),
                          Text("\$ ${totalHargaUSD.toStringAsFixed(2)}", style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.orange)),
                        ],
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        height: 45,
                        child: ElevatedButton(
                          onPressed: _prosesCheckout,
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.green, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                          child: const Text("PROSES CHECKOUT", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}