import 'package:flutter/material.dart';
import '../data/database/sqlite_helper.dart';
import '../models/user_model.dart';

class AuthProvider with ChangeNotifier {
  final SqliteHelper _dbHelper = SqliteHelper();

  UserModel? _currentUser;
  bool _isLoading = false;
  bool _isLoggedIn = false;

  // Getter untuk diakses oleh halaman UI
  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _isLoggedIn;

  // ==================== CEK STATUS LOGIN SAAT APLIKASI DIBUKA ====================
  Future<void> checkLoginStatus() async {
    _isLoading = true;
    notifyListeners();

    try {
      // Mengambil profil aktif dari database SQLite
      final user = await _dbHelper.getUserProfile();
      if (user != null) {
        _currentUser = user;
        _isLoggedIn = true;
      } else {
        _isLoggedIn = false;
      }
    } catch (e) {
      _isLoggedIn = false;
    } finally {
      _isLoading = false;
      notifyListeners(); // Memperbarui UI secara reaktif
    }
  }

  // ==================== FUNGSI LOGIN / REGISTER RIIL ====================
  Future<bool> login(String username, String email) async {
    _isLoading = true;
    notifyListeners();

    try {
      // Membuat objek user riil berdasarkan input form teks dari user
      UserModel userBaru = UserModel(
        username: username,
        email: email,
        isBiometricEnabled: false, // Default awal mati sebelum diaktifkan di profil
      );

      // Simpan data fisik pengguna ke dalam database lokal
      await _dbHelper.saveUserProfile(userBaru);

      _currentUser = userBaru;
      _isLoggedIn = true;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // ==================== UPDATE FOTO PROFIL (DARI HARDWARE KAMERA) ====================
  Future<void> updateProfilePicture(String pathGambarAsli) async {
    if (_currentUser == null) return;

    try {
      // Membuat objek user baru dengan path foto dari storage internal HP
      UserModel updatedUser = UserModel(
        id: _currentUser!.id,
        username: _currentUser!.username,
        email: _currentUser!.email,
        pathFotoProfil: pathGambarAsli,
        isBiometricEnabled: _currentUser!.isBiometricEnabled,
      );

      await _dbHelper.saveUserProfile(updatedUser);
      _currentUser = updatedUser;
      notifyListeners(); // UI di halaman profil akan langsung berganti ke foto baru
    } catch (e) {
      debugPrint("Gagal memperbarui foto profil: $e");
    }
  }

  // ==================== UPDATE STATUS BIOMETRIK (SIDIK JARI) ====================
  Future<void> toggleBiometric(bool isEnabled) async {
    if (_currentUser == null) return;

    try {
      UserModel updatedUser = UserModel(
        id: _currentUser!.id,
        username: _currentUser!.username,
        email: _currentUser!.email,
        pathFotoProfil: _currentUser!.pathFotoProfil,
        isBiometricEnabled: isEnabled,
      );

      await _dbHelper.saveUserProfile(updatedUser);
      _currentUser = updatedUser;
      notifyListeners();
    } catch (e) {
      debugPrint("Gagal mengubah pengaturan biometrik: $e");
    }
  }

  // ==================== FUNGSI KELUAR (LOGOUT) ====================
  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();

    // Sesuai kriteria manajemen sesi bersih, hapus sesi di SQLite
    final db = await _dbHelper.database;
    await db.delete('user_profile');

    _currentUser = null;
    _isLoggedIn = false;
    _isLoading = false;
    notifyListeners();
  }
}