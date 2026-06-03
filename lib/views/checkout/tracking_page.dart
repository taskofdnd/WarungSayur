import 'dart:async';
import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart'; // Import package sensor

class TrackingPage extends StatefulWidget {
  final String koordinatLBS;

  const TrackingPage({super.key, required this.koordinatLBS});

  @override
  State<TrackingPage> createState() => _TrackingPageState();
}

class _TrackingPageState extends State<TrackingPage> {
  // Variabel untuk interaksi Sensor Akselerometer
  double _kecepatanKurir = 20.0; // Kecepatan awal simulasi (km/jam)
  StreamSubscription<AccelerometerEvent>? _sensorSubscription;

  // Status pengiriman (Timeline)
  int _currentStep = 1; // Default: Kurir sedang di jalan

  @override
  void initState() {
    super.initState();
    _initSensorHardware();
  }

  // Mengaktifkan pendengar sensor gerakan HP
  void _initSensorHardware() {
    _sensorSubscription = accelerometerEvents.listen((AccelerometerEvent event) {
      if (!mounted) return;
      
      // Mengalkulasi total sentakan/gerakan pada sumbu X, Y, Z
      double totalGerakan = event.x.abs() + event.y.abs() + event.z.abs();
      
      setState(() {
        // Jika HP digoyang/digerakkan, simulasi kecepatan kurir akan bertambah dinamis
        if (totalGerakan > 12) {
          _kecepatanKurir = 45.5; // Kurir ngebut karena jalanan lancar
        } else {
          _kecepatanKurir = 22.3; // Kurir santai / lampu merah
        }
      });
    });
  }

  @override
  void dispose() {
    // Wajib mematikan stream sensor saat keluar halaman agar baterai HP hemat
    _sensorSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Pelacakan Pengiriman"),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false, // Menghilangkan tombol back bawaan
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ==================== BOX 1: INTEGRASI SENSOR HARDWARE ====================
            Card(
              color: Colors.green[50],
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Colors.green[200]!)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    const Icon(Icons.speed_rounded, size: 45, color: Colors.green),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text("Kecepatan Kurir Pengantar:", style: TextStyle(fontSize: 13, color: Colors.grey)),
                          Text(
                            "${_kecepatanKurir.toStringAsFixed(1)} Km/Jam",
                            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.green),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            "💡 Info: Goyangkan HP kamu untuk mensimulasikan gerakan kurir via Sensor Akselerometer!",
                            style: TextStyle(fontSize: 10, color: Colors.black54, fontStyle: FontStyle.italic),
                          ),
                        ],
                      ),
                    )
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // ==================== BOX 2: DETAIL KOORDINAT LBS DESTINASI ====================
            const Text("Alamat Tujuan (LBS)", style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(10)),
              child: Row(
                children: [
                  const Icon(Icons.pin_drop_rounded, color: Colors.red),
                  const SizedBox(width: 10),
                  Text(
                    widget.koordinatLBS,
                    style: const TextStyle(fontFamily: 'monospace', fontSize: 13, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // ==================== BOX 3: VISUAL TIMELINE TRACKER ====================
            const Text("Status Perjalanan Sayur", style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            _buildTimelineStep(0, "Pesanan Diterima", "Penjual sedang mengemas sayur segar Anda", Icons.storefront_rounded),
            _buildTimelineStep(1, "Dalam Perjalanan", "Kurir sedang menuju ke lokasi Anda", Icons.delivery_dining_rounded),
            _buildTimelineStep(2, "Sampai di Lokasi", "Sayur telah sampai di titik koordinat", Icons.gite_rounded),
            
            const SizedBox(height: 35),

            // ==================== TOMBOL SELESAI ====================
            SizedBox(
              width: double.infinity,
              height: 45,
              child: ElevatedButton(
                onPressed: () {
                  // Kembali langsung ke Menu Utama Aplikasi
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                child: const Text("KEMBALI KE BERANDA", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimelineStep(int stepIndex, String title, String subtitle, IconData icon) {
    bool isDone = _currentStep >= stepIndex;
    bool isActive = _currentStep == stepIndex;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: isDone ? Colors.green : Colors.grey[300],
              child: Icon(icon, size: 18, color: isDone ? Colors.white : Colors.grey[600]),
            ),
            // Garis vertikal penghubung timeline
            if (stepIndex != 2)
              Container(
                width: 3,
                height: 40,
                color: _currentStep > stepIndex ? Colors.green : Colors.grey[300],
              ),
          ],
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.bold, 
                    fontSize: 14, 
                    color: isActive ? Colors.green : (isDone ? Colors.black87 : Colors.grey)
                  ),
                ),
                Text(subtitle, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ],
    );
  }
}