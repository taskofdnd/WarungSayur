import 'package:flutter/material.dart';
import '../../data/storage/secure_storage_helper.dart';
import '../../core/utils/app_routes.dart';

class WelcomePage extends StatefulWidget {
  const WelcomePage({super.key});

  @override
  State<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage> {
  final SecureStorageHelper _storageHelper = SecureStorageHelper();

  @override
  void initState() {
    super.initState();
    _checkAppSession();
  }

  Future<void> _checkAppSession() async {
    // Memberikan jeda 3 detik agar user bisa melihat logo/welcome screen
    await Future.delayed(const Duration(seconds: 3));

    // Cek apakah ada token JWT tersimpan di HP
    String? token = await _storageHelper.getToken();

    if (!mounted) return;

    if (token != null) {
      // JIKA ADA SESSION: Langsung arahkan ke halaman utama (Home)
      // Catatan: Di sini nanti ditambahkan logika Biometric Login sebelum push ke Home
      Navigator.pushReplacementNamed(context, AppRoutes.home);
    } else {
      // JIKA TIDAK ADA SESSION: Diarahkan ke halaman Login
      Navigator.pushReplacementNamed(context, AppRoutes.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.green, // Warna tema utama Warung Sayur
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Icon Keranjang Sayur sebagai Logo Sementara
            const Icon(
              Icons.shopping_basket_rounded,
              size: 120,
              color: Colors.white,
            ),
            const SizedBox(height: 24),
            // Nama Aplikasi
            const Text(
              "SayurFresh",
              style: TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 8),
            // Tagline Aplikasi
            Text(
              "Sayur Segar, Delivery Cepat & Terpercaya",
              style: TextStyle(
                fontSize: 16,
                color: Colors.green[100],
                fontStyle: FontStyle.italic,
              ),
            ),
            const SizedBox(height: 48),
            // Loading indicator estetik warna putih
            const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}