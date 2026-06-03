import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorageHelper {
  // Inisialisasi flutter_secure_storage dengan enkripsi aman
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  // Kunci statis untuk menyimpan token
  static const _keyJwtToken = 'jwt_token';
  static const _keyUsername = 'username';

  // Fungsi menyimpan token setelah login sukses
  Future<void> saveSession(String token, String username) async {
    await _storage.write(key: _keyJwtToken, value: token);
    await _storage.write(key: _keyUsername, value: username);
  }

  // Fungsi membaca token untuk pengecekan di Welcome Page
  Future<String?> getToken() async {
    return await _storage.read(key: _keyJwtToken);
  }

  // Fungsi membaca username untuk ditampilkan di Profil
  Future<String?> getUsername() async {
    return await _storage.read(key: _keyUsername);
  }

  // Fungsi hapus session saat user klik Logout
  Future<void> clearSession() async {
    await _storage.delete(key: _keyJwtToken);
    await _storage.delete(key: _keyUsername);
  }
}