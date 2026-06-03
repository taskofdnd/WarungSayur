import 'dart:async';
import 'package:flutter/material.dart';
import '../../views/checkout/tracking_page.dart';
import '../../core/utils/currency_formatter.dart';
import '../../data/database/sqlite_helper.dart';
import '../../models/order_model.dart';

class PaymentPage extends StatefulWidget {
  final double totalHargaIDR;
  final String koordinatLBS;

  const PaymentPage({
    super.key, 
    required this.totalHargaIDR, 
    required this.koordinatLBS,
  });

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  final SqliteHelper _dbHelper = SqliteHelper(); // Inisialisasi Database
  String _selectedMethod = 'QRIS';
  
  // Variabel untuk Fitur Sinkronisasi Waktu (Countdown 24 Jam)
  late DateTime _waktuBatasWIB;
  late Timer _timer;
  Duration _remainingTime = const Duration(hours: 24);

  // Variabel penampung hasil konversi mata uang makro
  double _totalUSD = 0;
  double _totalEUR = 0;
  double _totalSGD = 0;

  @override
  void initState() {
    super.initState();
    // Menetapkan batas waktu transaksi (24 jam dari sekarang)
    _waktuBatasWIB = DateTime.now().add(const Duration(hours: 24));
    _startCountdown();
    _hitungKonversiMataUang();
  }

  // Fungsi menghitung konversi mata uang secara dinamis berdasarkan nilai IDR inputan
  void _hitungKonversiMataUang() {
    setState(() {
      _totalUSD = widget.totalHargaIDR / 16000; // Asumsi kurs 1 USD = Rp 16.000
      _totalEUR = widget.totalHargaIDR / 17000; // Asumsi kurs 1 EUR = Rp 17.000
      _totalSGD = widget.totalHargaIDR / 11800; // Asumsi kurs 1 SGD = Rp 11.800
    });
  }

  void _startCountdown() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(() {
        _remainingTime = _waktuBatasWIB.difference(DateTime.now());
        if (_remainingTime.isNegative) {
          _timer.cancel();
        }
      });
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  // Fungsi Pembantu untuk Format Waktu Jam-Menit-Detik (HH:mm:ss)
  String _formatDuration(Duration duration) {
    if (duration.isNegative) return "00:00:00";
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    String hours = twoDigits(duration.inHours);
    String minutes = twoDigits(duration.inMinutes.remainder(60));
    String seconds = twoDigits(duration.inSeconds.remainder(60));
    return "$hours:$minutes:$seconds";
  }

  // Fungsi Pembantu untuk Format Waktu Kalender Digital (HH:mm)
  String _formatClock(DateTime time, int offsetHours) {
    final localTime = time.add(Duration(hours: offsetHours));
    String hour = localTime.hour.toString().padLeft(2, '0');
    String minute = localTime.minute.toString().padLeft(2, '0');
    return "$hour:$minute";
  }

  // Fungsi untuk menyimpan transaksi riil ke database lokal SQLite
  Future<void> _simpanTransaksiKeDatabase() async {
    // Membuat ID pesanan unik berbasis timestamp waktu saat ini
    String uniqueOrderId = "TRX-${DateTime.now().millisecondsSinceEpoch}";
    String tanggalSekarang = DateTime.now().toLocal().toString().split('.')[0];

    OrderModel orderBaru = OrderModel(
      orderId: uniqueOrderId,
      tanggal: tanggalSekarang,
      totalHargaIDR: widget.totalHargaIDR,
      totalHargaUSD: _totalUSD,
      metodePembayaran: _selectedMethod,
      koordinatLBS: widget.koordinatLBS,
      detailItems: "Pembelian Sayur Rill (IDR: ${widget.totalHargaIDR})", // Deskripsi item dinamis
    );

    // Proses insert data ke tabel orders SQLite
    await _dbHelper.insertOrder(orderBaru);
    // Mengosongkan keranjang setelah sukses check out
    await _dbHelper.clearCart(); 
  }

  void _konfirmasiPembayaranSelesai() async {
    // Jalankan fungsi simpan data nyata ke SQLite terlebih dahulu
    await _simpanTransaksiKeDatabase();

    if (!mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false, // User wajib menekan tombol lanjut
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.verified_user_rounded, color: Colors.green, size: 50),
        title: const Text("Transaksi Diproses"),
        content: const Text("Sistem telah memverifikasi pembayaran Anda dan menyimpannya ke riwayat database. Klik lanjut untuk melacak kurir."),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context); // Tutup dialog pop-up
              
              // Buka Halaman Pelacakan dengan membawa parameter koordinat LBS
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => TrackingPage(koordinatLBS: widget.koordinatLBS),
                ),
              );
            },
            child: const Text("Lanjut Lacak", style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Pembayaran SayurFresh"),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ==================== BOX 1: HITUNG MUNDUR & KONVERSI WAKTU ZONA ====================
            Card(
              color: Colors.red[50],
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Colors.red[200]!)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    const Text("Selesaikan Pembayaran Dalam Waktu:", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red)),
                    const SizedBox(height: 8),
                    Text(
                      _formatDuration(_remainingTime),
                      style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, fontFamily: 'monospace', color: Colors.red),
                    ),
                    const Divider(height: 24),
                    const Text("Batas Waktu Berdasarkan Zona Waktu Indonesia:", style: TextStyle(fontSize: 12, color: Colors.grey)),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildZoneTimeTile("WIB", _formatClock(_waktuBatasWIB, 0)),
                        _buildZoneTimeTile("WITA", _formatClock(_waktuBatasWIB, 1)),
                        _buildZoneTimeTile("WIT", _formatClock(_waktuBatasWIB, 2)),
                      ],
                    )
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // ==================== BOX 2: TOTAL TAGIHAN (MULTICURRENCY) ====================
            const Text("Total Tagihan Internasional", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(10)),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Format IDR (Lokal):", style: TextStyle(color: Colors.black54)),
                      Text(CurrencyFormatter.toIDR(widget.totalHargaIDR), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green)),
                    ],
                  ),
                  const Divider(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Konversi USD:", style: TextStyle(fontSize: 13, color: Colors.grey)),
                      Text(CurrencyFormatter.toUSD(_totalUSD), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.blue)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Konversi EUR:", style: TextStyle(fontSize: 13, color: Colors.grey)),
                      Text(CurrencyFormatter.toEUR(_totalEUR), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.deepPurple)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Konversi SGD:", style: TextStyle(fontSize: 13, color: Colors.grey)),
                      Text(CurrencyFormatter.toSGD(_totalSGD), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.orange)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // ==================== BOX 3: PILIHAN METODE PEMBAYARAN ====================
            const Text("Pilih Metode Pembayaran", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            _buildMethodRadioTile('QRIS', Icons.qr_code_scanner_rounded, 'Bayar otomatis via aplikasi bank/e-wallet'),
            _buildMethodRadioTile('Transfer Bank Mandiri', Icons.account_balance_rounded, 'VA: 88790123456789'),
            _buildMethodRadioTile('Gopay / ShopeePay', Icons.account_balance_wallet_rounded, 'Konfirmasi instan lewat aplikasi'),
            const SizedBox(height: 30),

            // ==================== TOMBOL KONFIRMASI ====================
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _konfirmasiPembayaranSelesai,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                child: const Text("SAYA SUDAH BAYAR", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildZoneTimeTile(String zone, String timeStr) {
    return Column(
      children: [
        Text(zone, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.black87)),
        Text("$timeStr Besok", style: const TextStyle(fontSize: 13, color: Colors.black54)),
      ],
    );
  }

  Widget _buildMethodRadioTile(String value, IconData icon, String subtitle) {
    return Card(
      elevation: 1,
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: RadioListTile<String>(
        value: value,
        groupValue: _selectedMethod,
        title: Row(
          children: [
            Icon(icon, color: Colors.green, size: 20),
            const SizedBox(width: 10),
            Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          ],
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(left: 30),
          child: Text(subtitle, style: const TextStyle(fontSize: 12)),
        ),
        activeColor: Colors.green,
        onChanged: (String? val) {
          setState(() {
            _selectedMethod = val!;
          });
        },
      ),
    );
  }
}