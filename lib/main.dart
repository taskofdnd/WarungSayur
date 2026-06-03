import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; 
import '../../core/utils/app_routes.dart';
import 'providers/auth_provider.dart';
import 'providers/cart_provider.dart';
import 'providers/tracking_provider.dart';

void main() {
  // Membungkus MyApp dengan MultiProvider agar state bisa diakses reaktif di seluruh halaman
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()..checkLoginStatus()),
        ChangeNotifierProvider(create: (_) => CartProvider()..muatKeranjang()),
        ChangeNotifierProvider(create: (_) => TrackingProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SayurFresh',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green), // Pembaruan standar Material 3 terbaru
        useMaterial3: true,
      ),
      // Menentukan halaman pertama kali dibuka adalah Welcome Page (/)
      initialRoute: AppRoutes.welcome,
      routes: AppRoutes.getRoutes(),
    );
  }
}