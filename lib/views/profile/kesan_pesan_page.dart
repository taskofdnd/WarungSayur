import 'package:flutter/material.dart';

class KesanPesanPage extends StatefulWidget {
  const KesanPesanPage({super.key});

  @override
  State<KesanPesanPage> createState() => _KesanPesanPageState();
}

class _KesanPesanPageState extends State<KesanPesanPage> {
  final _formKey = GlobalKey<FormState>();
  final _feedbackController = TextEditingController();
  double _rating = 5.0;

  @override
  void dispose() {
    _feedbackController.dispose();
    super.dispose();
  }

  void _kirimKesanPesan() {
    if (_formKey.currentState!.validate()) {
      // Simulasi pengiriman data umpan balik sukses
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Terima kasih! Kesan dan pesan Anda berhasil disimpan."),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 2),
        ),
      );
      _feedbackController.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Kesan & Pesan"),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ==================== BAGIAN KESAN DEVELOPER ====================
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                color: Colors.green[50],
                child: const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.thumb_up_alt_rounded, color: Colors.green, size: 28),
                          Icon(Icons.rate_review_rounded, color: Colors.green, size: 28),
                          SizedBox(width: 8),
                          Text(
                            "Kesan Penyusunan",
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green),
                          ),
                        ],
                      ),
                      SizedBox(height: 10),
                      Text(
                        "Pengembangan aplikasi SayurFresh ini memberikan pengalaman luar biasa dalam mengintegrasikan manajemen state reaktif, basis data lokal SQLite untuk fitur offline, hingga pemanfaatan hardware internal smartphone seperti sensor akselerometer. Proses perancangan arsitektur yang bersih membantu memahami pentingnya standardisasi dan audit kualitas perangkat lunak.",
                        style: TextStyle(fontSize: 14, height: 1.5, color: Colors.black87),
                        textAlign: TextAlign.justify,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // ==================== BAGIAN PESAN DEVELOPER ====================
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                color: Colors.orange[50],
                child: const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.rocket_launch_rounded, color: Colors.orange, size: 28),
                          SizedBox(width: 8),
                          Text(
                            "Pesan & Harapan",
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.deepOrangeAccent),
                          ),
                        ],
                      ),
                      SizedBox(height: 10),
                      Text(
                        "Diharapkan sistem SayurFresh ini dapat terus dikembangkan dengan jangkauan API eksternal yang lebih luas, kecerdasan buatan (AI) yang lebih matang untuk prediksi kesegaran komoditas secara real-time, serta sistem pelacakan logistik yang presisi demi mendukung ekosistem ketahanan pangan lokal yang berkelanjutan.",
                        style: TextStyle(fontSize: 14, height: 1.5, color: Colors.black87),
                        textAlign: TextAlign.justify,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // ==================== FORM FEEDBACK INTERAKTIF ====================
              const Text(
                "Berikan Penilaian Anda terhadap Aplikasi",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Slider(
                      value: _rating,
                      min: 1.0,
                      max: 5.0,
                      divisions: 4,
                      activeColor: Colors.green,
                      inactiveColor: Colors.green[100],
                      label: _rating.toStringAsFixed(0),
                      onChanged: (value) {
                        setState(() {
                          _rating = value;
                        });
                      },
                    ),
                  ),
                  Text(
                    "${_rating.toStringAsFixed(0)} / 5 ⭐",
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.green),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _feedbackController,
                maxLines: 4,
                decoration: InputDecoration(
                  labelText: "Tulis Kesan/Pesan Tambahan Penguji...",
                  hintText: "Masukkan masukan atau saran evaluasi di sini...",
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Colors.green, width: 2),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return "Kolom umpan balik tidak boleh kosong";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _kirimKesanPesan,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    "SIMPAN EVALUASI",
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}