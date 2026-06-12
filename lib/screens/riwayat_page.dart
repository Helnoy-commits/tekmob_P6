import 'package:flutter/material.dart';
import 'dart:io';
import '../database/database_helper.dart';

class RiwayatPage extends StatefulWidget {
  const RiwayatPage({super.key});

  @override
  State<RiwayatPage> createState() => _RiwayatPageState();
}

class _RiwayatPageState extends State<RiwayatPage> {
  List<dynamic> _laporanList = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _muatRiwayatLaporan();
  }

  Future<void> _muatRiwayatLaporan() async {
    setState(() => _isLoading = true);
    final data = await DatabaseHelper.getNotes();
    setState(() {
      _laporanList = data ?? [];
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    // 1. DEKLARASI THEME (Ini yang tadi terlupa sehingga memicu error merah)
    final theme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F6),
      appBar: AppBar(
        title: const Text(
          'Arsip Laporan', 
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        backgroundColor: theme.primary,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(theme.primary)))
          : _laporanList.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.folder_open_rounded, size: 70, color: Colors.grey),
                      const SizedBox(height: 12),
                      Text(
                        'Belum ada riwayat laporan.',
                        style: TextStyle(color: Colors.grey[600], fontSize: 15, fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: _laporanList.length,
                  itemBuilder: (context, index) {
                    // Ekstraksi map dengan aman untuk menghindari error tipe data Object
                    final Map<dynamic, dynamic> item = _laporanList[index] as Map<dynamic, dynamic>;

                    final String title = item['title'] != null ? item['title'].toString() : '-';
                    final String content = item['content'] != null ? item['content'].toString() : '-';
                    final String lat = item['latitude'] != null ? item['latitude'].toString() : '0';
                    final String lon = item['longitude'] != null ? item['longitude'].toString() : '0';
                    final String imgPath = item['image_path'] != null ? item['image_path'].toString() : '';

                    return Card(
                      margin: const EdgeInsets.only(bottom: 20),
                      elevation: 3,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      color: Colors.white,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Validasi file gambar sebelum dirender agar tidak crash
                          if (imgPath.isNotEmpty && File(imgPath).existsSync())
                            ClipRRect(
                              borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
                              child: Image.file(
                                File(imgPath), 
                                height: 180, 
                                width: double.infinity, 
                                fit: BoxFit.cover,
                              ),
                            ),
                          Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  title, 
                                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: theme.primary),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  content,
                                  style: TextStyle(color: Colors.grey[700], height: 1.4),
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    const Icon(Icons.location_on_rounded, size: 16, color: Colors.redAccent),
                                    const SizedBox(width: 4),
                                    Expanded(
                                      child: Text(
                                        "Lokasi: $lat, $lon",
                                        style: TextStyle(fontSize: 12, color: Colors.grey[600], fontWeight: FontWeight.w500),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
    );
  }
}