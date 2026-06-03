import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';
import 'package:local_auth_android/local_auth_android.dart';
import '../../data/storage/secure_storage_helper.dart';
import '../../core/utils/app_routes.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final SecureStorageHelper _storageHelper = SecureStorageHelper();
  final LocalAuthentication _auth = LocalAuthentication();
  
  bool _obscureText = true;

  // Fungsi Login Manual via Input Form
  void _handleLogin() async {
    if (_formKey.currentState!.validate()) {
      String username = _usernameController.text;
      
      // Simulasi Enkripsi Session & Token dari Web Service
      // Di sini kita simpan session ke storage lokal agar fitur auto-login aktif
      await _storageHelper.saveSession("dummy_jwt_token_xyz123", username);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Selamat Datang, $username!'), backgroundColor: Colors.green),
      );
      
      // TODO: Pindahkan rute ke Main Navigation / Home setelah UI Home siap
      // Navigator.pushReplacementNamed(context, AppRoutes.home);
    }
  }

  // Fitur Autentikasi Biometrik (Sidik Jari / Face ID)
  Future<void> _handleBiometricLogin() async {
    try {
      // 1. Cek apakah HP mendukung fitur sensor biometrik
      bool isBiometricAvailable = await _auth.canCheckBiometrics;
      bool isDeviceSupported = await _auth.isDeviceSupported();

      if (isBiometricAvailable && isDeviceSupported) {
        // 2. Munculkan pop-up sensor sidik jari bawaan OS HP
        bool isAuthenticated = await _auth.authenticate(
          localizedReason: 'Tempelkan sidik jari Anda untuk masuk ke SayurFresh',
          authMessages: const [
            AndroidAuthMessages(
              signInTitle: 'Autentikasi Biometrik',
              cancelButton: 'Lain Kali',
            ),
            // Bagian IOSAuthMessages dihapus agar tidak error karena tidak diimport
          ],

        );

        if (isAuthenticated) {
          // Jika sidik jari cocok, cek apakah ada session lama
          String? savedUser = await _storageHelper.getUsername() ?? "Pengguna";
          
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Login Sidik Jari Berhasil! Halo $savedUser.'), backgroundColor: Colors.green),
          );
          
          // TODO: Jalankan navigasi ke halaman utama
          Navigator.pushReplacementNamed(context, AppRoutes.home);
        }
      } else {
        _showErrorSnackBar("Perangkat Anda tidak mendukung login biometrik.");
      }
    } catch (e) {
      _showErrorSnackBar("Terjadi kesalahan pada sensor biometrik.");
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 40.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(Icons.shopping_basket_rounded, size: 80, color: Colors.green),
                const SizedBox(height: 16),
                const Text(
                  "SayurFresh",
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.green),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 40),
                
                // Input Username
                TextFormField(
                  controller: _usernameController,
                  decoration: const InputDecoration(
                    labelText: "Username / Email",
                    prefixIcon: Icon(Icons.person, color: Colors.green),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) => value!.isEmpty ? "Username tidak boleh kosong" : null,
                ),
                const SizedBox(height: 16),

                // Input Password
                TextFormField(
                  controller: _passwordController,
                  obscureText: _obscureText,
                  decoration: InputDecoration(
                    labelText: "Password",
                    prefixIcon: const Icon(Icons.lock, color: Colors.green),
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      icon: Icon(_obscureText ? Icons.visibility_off : Icons.visibility),
                      onPressed: () => setState(() => _obscureText = !_obscureText),
                    ),
                  ),
                  validator: (value) => value!.isEmpty ? "Password tidak boleh kosong" : null,
                ),
                const SizedBox(height: 24),

                // Tombol Login Manual
                ElevatedButton(
                  onPressed: _handleLogin,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text("Masuk", style: TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(height: 20),

                // Tombol Login Biometrik (Sidik Jari)
                OutlinedButton.icon(
                  onPressed: _handleBiometricLogin,
                  icon: const Icon(Icons.fingerprint_rounded, size: 28, color: Colors.green),
                  label: const Text("Masuk dengan Sidik Jari", style: TextStyle(color: Colors.green, fontSize: 15)),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    side: const BorderSide(color: Colors.green, width: 1.5),
                  ),
                ),
                const SizedBox(height: 32),

                // Link Daftar Akun Baru
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text("Belum punya akun? "),
                    GestureDetector(
                      onTap: () => Navigator.pushReplacementNamed(context, AppRoutes.register),
                      child: const Text(
                        "Daftar Sekarang",
                        style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}