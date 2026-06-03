import 'package:flutter/material.dart';
import '../../views/auth/login_page.dart';
import '../../views/auth/register_page.dart';
import '../../views/welcome/welcome_page.dart';
import '../../views/main_navigation.dart';
import '../../views/mini_game/game_charter_page.dart';
import '../../views/profile/kesan_pesan_page.dart';

class AppRoutes {
  // 1. Definisi String Nama-Nama Rute Halaman
  static const String welcome = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home'; // Mengarah ke MainNavigation (BottomNav + Tabs)
  static const String gameCatcher = '/game-catcher';
  static const String kesanPesan = '/kesan-pesan';

  // 2. Pemetaan Rute Global untuk MaterialApp
  static Map<String, WidgetBuilder> getRoutes() {
    return {
      welcome: (context) => const WelcomePage(),
      login: (context) => const LoginPage(), 
      register: (context) => const RegisterPage(), 
      home: (context) => const MainNavigation(),
      gameCatcher: (context) => const GameCatcherPage(), // Daftarkan rute mini game
      kesanPesan: (context) => const KesanPesanPage(),   // Daftarkan rute kesan pesan
    };
  }
}