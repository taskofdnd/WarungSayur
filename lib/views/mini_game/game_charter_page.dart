import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

class GameCatcherPage extends StatefulWidget {
  const GameCatcherPage({super.key});

  @override
  State<GameCatcherPage> createState() => _GameCatcherPageState();
}

class _GameCatcherPageState extends State<GameCatcherPage> {
  // Status Game
  bool _isGameStarted = false;
  int _score = 0;
  int _lives = 3;
  late Timer _gameTimer;

  // Dimensi Area Game (Akan dihitung dinamis saat build)
  double _screenWidth = 0;
  double _screenHeight = 0;

  // Koordinat Keranjang Tampung (Sumbu X)
  double _basketX = 0.0;
  final double _basketWidth = 80.0;
  final double _basketHeight = 50.0;

  // Koordinat & Karakteristik Sayur Jatuh
  double _itemX = 0.0;
  double _itemY = -50.0;
  double _itemSpeed = 7.0; // Kecepatan jatuh objek (pixel per tick)
  String _currentSayur = "🥬";
  final List<String> _listSayurGame = ["🥬", "🥕", "🥦", "🍅", "🍆"];

  void _startGame() {
    setState(() {
      _score = 0;
      _lives = 3;
      _isGameStarted = true;
      _itemY = -50.0;
      _itemSpeed = 7.0;
      _basketX = (_screenWidth / 2) - (_basketWidth / 2); // Keranjang mulai dari tengah
      _spawnNewSayur();
    });

    // Game loop berjalan setiap 20 milidetik (~50 FPS) untuk pergerakan halus
    _gameTimer = Timer.periodic(const Duration(milliseconds: 20), (timer) {
      if (!mounted) return;
      
      setState(() {
        // 1. Jalankan objek sayur ke bawah
        _itemY += _itemSpeed;

        // 2. Cek Kondisi jika objek menyentuh area dasar/keranjang
        // Batas bawah keranjang berada di (_screenHeight - 160)
        double basketTopY = _screenHeight - 160;

        if (_itemY >= basketTopY && _itemY <= basketTopY + 20) {
          // Cek apakah koordinat X sayur masuk ke dalam rentang lebar keranjang
          if (_itemX + 30 >= _basketX && _itemX <= _basketX + _basketWidth) {
            _score += 10; // Dapat poin
            _itemSpeed += 0.5; // Game semakin lama semakin cepat tantangannya
            _spawnNewSayur();
          }
        }

        // 3. Kondisi jika sayur luput/jatuh ke tanah
        if (_itemY > _screenHeight - 100) {
          _lives -= 1; // Nyawa berkurang
          if (_lives <= 0) {
            _gameTimer.cancel();
            _isGameStarted = false;
            _showGameOverDialog();
          } else {
            _spawnNewSayur();
          }
        }
      });
    });
  }

  void _spawnNewSayur() {
    final random = Random();
    _itemY = -50.0; // Reset posisi ke atas langit layar
    // Mengacak koordinat horizontal agar sayur muncul dari kanan-kiri acak
    _itemX = random.nextDouble() * (_screenWidth - 40);
    // Mengacak jenis karakter buah/sayur yang jatuh
    _currentSayur = _listSayurGame[random.nextInt(_listSayurGame.length)];
  }

  void _showGameOverDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text("Game Over! 🏁", style: TextStyle(fontWeight: FontWeight.bold)),
        content: Text("Bagus sekali! Kamu berhasil mengumpulkan total skor sebanyak $_score poin."),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _startGame(); // Mengulang permainan kembali
            },
            child: const Text("Main Lagi", style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
          )
        ],
      ),
    );
  }

  @override
  void dispose() {
    if (_isGameStarted) _gameTimer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Mengambil ukuran layar perangkat secara dinamis
    _screenWidth = MediaQuery.of(context).size.width;
    _screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Mini Game Tangkap Sayur"),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: Stack(
        children: [
          // Background Canvas Game gradasi langit cerah
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.blue[100]!, Colors.green[50]!],
              ),
            ),
          ),

          if (!_isGameStarted && _score == 0)
            // ==================== TAMPILAN AWAL SEBELUM MULAI ====================
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.videogame_asset_rounded, size: 80, color: Colors.green),
                  const SizedBox(height: 10),
                  const Text("Sayur Catcher Game", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 40, vertical: 8),
                    child: Text(
                      "Geser keranjang di bawah untuk menangkap sayuran organik segar yang jatuh dari langit!",
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.black54),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _startGame,
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green, padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12)),
                    child: const Text("MULAI GAME", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),

          if (_isGameStarted) ...[
            // ==================== PANEL SKOR & NYAWA (HUD) ====================
            Positioned(
              top: 20,
              left: 20,
              right: 20,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("Skor: $_score", style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.green)),
                  Row(
                    children: List.generate(3, (index) {
                      return Icon(
                        index < _lives ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                        color: Colors.red,
                        size: 28,
                      );
                    }),
                  )
                ],
              ),
            ),

            // ==================== OBJEK SAYUR JATUH ====================
            Positioned(
              top: _itemY,
              left: _itemX,
              child: Text(
                _currentSayur,
                style: const TextStyle(fontSize: 40),
              ),
            ),

            // ==================== KERANJANG TAMPUNG (CONTROLLER GESER) ====================
            Positioned(
              bottom: 100,
              left: _basketX,
              child: GestureDetector(
                onHorizontalDragUpdate: (details) {
                  setState(() {
                    // Mengubah posisi koordinat X keranjang sesuai tarikan jari user
                    _basketX += details.delta.dx;
                    
                    // Pembatas agar keranjang tidak keluar dari tepi layar HP
                    if (_basketX < 0) _basketX = 0;
                    if (_basketX > _screenWidth - _basketWidth) {
                      _basketX = _screenWidth - _basketWidth;
                    }
                  });
                },
                child: Container(
                  width: _basketWidth,
                  height: _basketHeight,
                  decoration: BoxDecoration(
                    color: Colors.amber[800],
                    borderRadius: const BorderRadius.vertical(bottom: Radius.circular(30), top: Radius.circular(8)),
                    boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 3))],
                  ),
                  child: const Center(
                    child: Icon(Icons.shopping_basket_rounded, color: Colors.white, size: 28),
                  ),
                ),
              ),
            ),
          ]
        ],
      ),
    );
  }
}