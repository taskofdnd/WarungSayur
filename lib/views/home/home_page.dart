import 'package:flutter/material.dart';
import '../../data/database/sqlite_helper.dart';
import '../../models/sayur_model.dart'; 
import 'ai_chat_page.dart';
import '../home/widgets/sayur_card.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final SqliteHelper _dbHelper = SqliteHelper();
  List<Map<String, dynamic>> _katalogSayur = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadKatalogDariModel();
  }

  // Fungsi untuk mengambil data katalog terpusat dari Model
  void _loadKatalogDariModel() {
    setState(() {
      // Mengambil daftar data dari SayurModel yang telah disepakati
      _katalogSayur = SayurModel.getKatalogSayur(); 
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Katalog SayurFresh"),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.green))
          : Column(
              children: [
                // ==================== BANNER ASISTEN AI GEMINI ====================
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const AiChatPage()),
                    );
                  },
                  child: Container(
                    width: double.infinity,
                    margin: const EdgeInsets.all(16),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.green[50],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.green[200]!),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.auto_awesome_rounded, size: 40, color: Colors.green),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "Asisten Memasak AI Aktif",
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.green),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                "Klik di sini untuk chat langsung & tanya resep otomatis dengan Gemini AI!",
                                style: TextStyle(fontSize: 12, color: Colors.green[800]),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.arrow_forward_ios_rounded, size: 16, color: Colors.green),
                      ],
                    ),
                  ),
                ),

                // ==================== GRID KATALOG PRODUK SAYUR ====================
                Expanded(
                  child: _katalogSayur.isEmpty
                      ? Center(
                          child: Text(
                            "Katalog kosong atau gagal memuat data.",
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                        )
                      : GridView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            childAspectRatio: 0.78, // Disesuaikan agar rasio tinggi kartu komponen pas dan seimbang
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                          ),
                          itemCount: _katalogSayur.length,
                          itemBuilder: (context, index) {
                            final sayur = _katalogSayur[index];
                            
                            // Mengganti potongan kode card manual lama dengan komponen SayurCard modular reaktif
                            return SayurCard(produk: sayur);
                          },
                        ),
                ),
              ],
            ),
    );
  }
}