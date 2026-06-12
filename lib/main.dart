import 'package:flutter/material.dart';
import './screens/form_laporan_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Portal Laporan Lapangan',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        // Menggunakan paduan warna teal estetik yang sesuai dengan tema sebelumnya
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF028090),
          primary: const Color(0xFF028090),
          surface: const Color(0xFFF0F4F5), // Warna background halaman biar senada
        ),
        // Mengatur tema AppBar secara global agar otomatis berwarna teal tua dengan teks putih
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF028090),
          foregroundColor: Colors.white,
          elevation: 0,
        ),
      ),
      home: const FormLaporanPage(),
    );
  }
}