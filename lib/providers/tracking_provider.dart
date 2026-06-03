import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

class TrackingProvider with ChangeNotifier {
  // Status Simulasi Kurir
  double _jarakKurirMeter = 1500.0; // Jarak awal kurir (1.5 KM)
  String _statusPengiriman = "Kurir sedang menuju ke lokasi Anda";
  bool _isSampai = false;
  Timer? _trackingTimer;

  // Status Sensor Akselerometer HP (Data Riil dari Hardware)
  double _sensorX = 0.0;
  double _sensorY = 0.0;
  double _sensorZ = 0.0;
  String _responsGuncangan = "HP Stabil (Kurir Bergerak Normal)";

  // Getter untuk diakses oleh Halaman UI (tracking_page.dart)
  double get jarakKurirMeter => _jarakKurirMeter;
  String get statusPengiriman => _statusPengiriman;
  bool get isSampai => _isSampai;
  double get sensorX => _sensorX;
  double get sensorY => _sensorY;
  double get sensorZ => _sensorZ;
  String get responsGuncangan => _responsGuncangan;

  // ==================== 1. LOGIKA SIMULASI GERAKAN KURIR (TIME-BASED) ====================
  void mulaiPelacakan() {
    // Reset status jika pelacakan diulang
    _jarakKurirMeter = 1500.0;
    _statusPengiriman = "Kurir sedang menuju ke lokasi Anda";
    _isSampai = false;
    
    _trackingTimer?.cancel(); // Batalkan timer lama jika ada

    // Timer berjalan setiap 1 detik untuk mensimulasikan kurir mendekat riil
    _trackingTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_jarakKurirMeter > 0) {
        // Setiap detik, jarak berkurang secara acak antara 10 - 30 meter
        _jarakKurirMeter -= (10 + Random().nextInt(20));
        
        if (_jarakKurirMeter <= 300 && _jarakKurirMeter > 0) {
          _statusPengiriman = "Kurir sudah dekat dengan lokasi Anda!";
        }
        
        if (_jarakKurirMeter <= 0) {
          _jarakKurirMeter = 0.0;
          _statusPengiriman = "Kurir telah sampai! Silakan ambil sayur Anda.";
          _isSampai = true;
          _trackingTimer?.cancel();
        }
        notifyListeners(); // Perbarui UI secara reaktif setiap ada perubahan jarak
      }
    });
  }

  // ==================== 2. LOGIKA UPDATE SENSOR AKSELEROMETER RIIL ====================
  void updateSensorData(double x, double y, double z) {
    _sensorX = x;
    _sensorY = y;
    _sensorZ = z;

    // Menghitung total magnitudo guncangan menggunakan rumus matematika vektor gaya
    // Guncangan normal gravitasi bumi di kondisi diam adalah sekitar 9.8 m/s²
    double guncanganTotal = sqrt(x * x + y * y + z * z);

    if (guncanganTotal > 15.0) {
      // Jika HP digoyang keras oleh user, kurir ikut ngebut (efek interaktif sensor)
      _responsGuncangan = "Guncangan Terdeteksi! Kurir melaju lebih cepat!";
      if (_jarakKurirMeter > 50) {
        _jarakKurirMeter -= 50; // Bonus potongan jarak karena HP digoyang
      }
    } else {
      _responsGuncangan = "HP Stabil (Kurir Bergerak Normal)";
    }
    
    notifyListeners();
  }

  // ==================== CLEAN UP LOGS ====================
  @override
  void dispose() {
    _trackingTimer?.cancel();
    super.dispose();
  }
}