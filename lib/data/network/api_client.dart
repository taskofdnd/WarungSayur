import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiClient {
  // Base URL server API (Sesuaikan dengan URL API Tugas Akhir / Mock API kamu jika ada)
  static const String _baseUrl = 'https://api.sayurfresh.local/v1';

  // Header standar untuk request API
  Map<String, String> _getHeaders() {
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
  }

  // ==================== METHOD GET ====================
  // Digunakan untuk mengambil data dari server (misal: cek harga pasar terupdate)
  Future<dynamic> get(String endpoint) async {
    final url = Uri.parse('$_baseUrl$endpoint');
    
    try {
      final response = await http.get(url, headers: _getHeaders());
      return _prosesResponse(response);
    } catch (e) {
      throw Exception('Gagal terhubung ke server (GET): $e');
    }
  }

  // ==================== METHOD POST ====================
  // Digunakan untuk mengirim data (misal: kirim hasil scan OCR koran atau data pesanan riil)
  Future<dynamic> post(String endpoint, Map<String, dynamic> body) async {
    final url = Uri.parse('$_baseUrl$endpoint');
    
    try {
      final response = await http.post(
        url,
        headers: _getHeaders(),
        body: jsonEncode(body),
      );
      return _prosesResponse(response);
    } catch (e) {
      throw Exception('Gagal terhubung ke server (POST): $e');
    }
  }

  // ==================== ERROR HANDLING & RESPONSE PROCESSOR ====================
  // Memeriksa status code HTTP secara terpusat sesuai standar audit sistem
  dynamic _prosesResponse(http.Response response) {
    switch (response.statusCode) {
      case 200:
      case 201:
        // Jika sukses, langsung dekode JSON menjadi Map atau List Dart
        return jsonDecode(response.body);
      case 400:
        throw Exception('Request Kurang Lengkap (400): ${response.body}');
      case 401:
        throw Exception('Sesi Berakhir / Tidak Diizinkan (401)');
      case 500:
        throw Exception('Server Internal Sedang Gangguan (500)');
      default:
        throw Exception('Terjadi Kesalahan Eksternal (${response.statusCode}): ${response.body}');
    }
  }
}