import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/cart_provider.dart';
import '../../../core/utils/currency_formatter.dart';


class SayurCard extends StatelessWidget {
  final Map<String, dynamic> produk;

  const SayurCard({
    super.key,
    required this.produk,
  });

  @override
  Widget build(BuildContext context) {
    // Mengambil data dari map produk riil database SQLite katalog
    final String sayurId = produk['sayur_id'] ?? '';
    final String nama = produk['nama'] ?? 'Tanpa Nama';
    final double harga = (produk['harga'] is int) 
        ? (produk['harga'] as int).toDouble() 
        : (produk['harga'] ?? 0.0);
    final String stok = produk['stok']?.toString() ?? '0';
    final String gambar = produk['gambar'] ?? '';

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Bagian Gambar Produk
          Expanded(
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
              child: Container(
                width: double.infinity,
                color: Colors.green[50],
                child: gambar.isNotEmpty
                    ? Image.asset(
                        gambar,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          // Fallback jika file fisik gambar belum dimasukkan ke assets
                          return const Icon(Icons.image_not_supported, size: 50, color: Colors.grey);
                        },
                      )
                    : const Icon(Icons.image_not_supported, size: 50, color: Colors.grey),
              ),
            ),
          ),
          
          // 2. Bagian Detail Informasi Produk
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  nama,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  "Stok: $stok kg",
                  style: const TextStyle(
                    fontSize: 11,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Menampilkan harga riil terformat Rupiah menggunakan CurrencyFormatter
                    Flexible(
                      child: Text(
                        CurrencyFormatter.toIDR(harga),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                          fontSize: 13,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    
                    // 3. Tombol Tambah ke Keranjang Riil
                    Container(
                      height: 32,
                      width: 32,
                      decoration: const BoxDecoration(
                        color: Colors.green,
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        padding: EdgeInsets.zero,
                        icon: const Icon(Icons.add, color: Colors.white, size: 18),
                        onPressed: () {
                          // Memanggil CartProvider untuk menyimpan item ke SQLite secara reaktif
                          context.read<CartProvider>().tambahKeKeranjang(
                                sayurId: sayurId,
                                nama: nama,
                                harga: harga,
                                gambar: gambar,
                              );

                          // Menampilkan notifikasi visual umpan balik ke pengguna
                          ScaffoldMessenger.of(context).hideCurrentSnackBar();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text("$nama berhasil masuk keranjang!"),
                              duration: const Duration(seconds: 1),
                              backgroundColor: Colors.green,
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}