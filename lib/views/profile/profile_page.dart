import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../data/storage/secure_storage_helper.dart';
import '../../core/utils/app_routes.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final SecureStorageHelper _storageHelper = SecureStorageHelper();
  final ImagePicker _picker = ImagePicker();
  
  String _username = "Memuat...";
  File? _imageFile;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  // Mengambil nama user yang login dari Secure Storage
  Future<void> _loadUserData() async {
    String? savedUser = await _storageHelper.getUsername();
    setState(() {
      _username = savedUser ?? "Pengguna SayurFresh";
    });
  }

  // Logika utama mengambil foto dari Kamera atau Galeri HP
  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        imageQuality: 50, // Kompresi gambar sebesar 50% agar hemat penyimpanan HP
      );
      
      if (pickedFile != null) {
        setState(() {
          _imageFile = File(pickedFile.path); // Mengubah XFile menjadi File Dart untuk ditampilkan
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Gagal mengakses kamera/galeri")),
      );
    }
  }

  // Fungsi Logout membersihkan session token dan kembali ke gerbang Login
  void _handleLogout() async {
    await _storageHelper.clearSession();
    if (!mounted) return;
    // Mengosongkan tumpukan halaman (stack) agar user tidak bisa klik 'Back' kembali ke profil
    Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Profil Pengguna"),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            onPressed: _handleLogout,
            tooltip: "Keluar Aplikasi",
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            const SizedBox(height: 20),
            
            // komponen visual Avatar Foto Profil
            Center(
              child: Stack(
                children: [
                  CircleAvatar(
                    radius: 60,
                    backgroundColor: Colors.green[100],
                    backgroundImage: _imageFile != null ? FileImage(_imageFile!) : null,
                    child: _imageFile == null
                        ? const Icon(Icons.person, size: 70, color: Colors.green)
                        : null,
                  ),
                  // Tombol Kamera Kecil di pojok bawah foto untuk memicu Image Picker
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: CircleAvatar(
                      backgroundColor: Colors.green,
                      radius: 20,
                      child: IconButton(
                        icon: const Icon(Icons.camera_alt, size: 18, color: Colors.white),
                        onPressed: () {
                          // Menampilkan menu pilihan dari bawah (Kamera / Galeri)
                          showModalBottomSheet(
                            context: context,
                            builder: (context) => _buildImagePickerModal(),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            
            // Teks Detail Pengguna
            Text(
              _username,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const Text(
              "Status: Mahasiswa Aktif",
              style: TextStyle(color: Colors.grey),
            ),
            const Divider(height: 40, thickness: 1),

            // Tombol Menu Menuju Halaman Kesan & Saran Kuliah TPM
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              child: ListTile(
                leading: const Icon(Icons.rate_review_rounded, color: Colors.green),
                title: const Text("Kesan & Saran Mata Kuliah", style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: const Text("Input feedback pembelajaran TPM"),
                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const KesanSaranPage()),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Widget Modal Bottom Sheet untuk memilih sumber gambar
  Widget _buildImagePickerModal() {
    return SafeArea(
      child: Wrap(
        children: [
          ListTile(
            leading: const Icon(Icons.photo_library),
            title: const Text('Ambil dari Galeri'),
            onTap: () {
              Navigator.pop(context); // Tutup modal bottom sheet
              _pickImage(ImageSource.gallery); // Jalankan fungsi buka galeri
            },
          ),
          ListTile(
            leading: const Icon(Icons.camera_alt),
            title: const Text('Ambil dari Kamera langsung'),
            onTap: () {
              Navigator.pop(context); // Tutup modal bottom sheet
              _pickImage(ImageSource.camera); // Jalankan fungsi buka kamera
            },
          ),
        ],
      ),
    );
  }
}

// =========================================================================
// WIDGET HALAMAN BARU: Kesan & Saran (Digabung di bawah agar hemat file)
// =========================================================================
class KesanSaranPage extends StatelessWidget {
  const KesanSaranPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Kesan & Saran TPM"),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              "Kesan & Saran Selama Kuliah Teknologi Pemrograman Mobile",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green),
            ),
            const SizedBox(height: 20),
            const Text(
              "Kesan:",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 4),
            const Text(
              "Pembelajaran materi praktis sangat menantang dan seru, terutama saat mengintegrasikan logika bisnis, sensor hardware HP, dan kecerdasan buatan (AI) ke dalam satu aplikasi Flutter.",
              style: TextStyle(fontStyle: FontStyle.italic, color: Colors.black87),
            ),
            const SizedBox(height: 20),
            const Text(
              "Saran:",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 4),
            const Text(
              "Porsi pengerjaan tugas proyek kelompok atau latihan coding mandiri di kelas bisa lebih diperbanyak, agar pemahaman arsitektur aplikasi (seperti pemisahan file logic dan UI) bisa semakin matang.",
              style: TextStyle(fontStyle: FontStyle.italic, color: Colors.black87),
            ),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child: const Text("Kembali", style: TextStyle(color: Colors.white, fontSize: 16)),
            )
          ],
        ),
      ),
    );
  }
}