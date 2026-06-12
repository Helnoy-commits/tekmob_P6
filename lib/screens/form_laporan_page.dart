import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import 'dart:io';
import '../database/database_helper.dart';
import 'riwayat_page.dart';

class FormLaporanPage extends StatefulWidget {
  const FormLaporanPage({super.key});

  @override
  State<FormLaporanPage> createState() => _FormLaporanPageState();
}

class _FormLaporanPageState extends State<FormLaporanPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descController = TextEditingController();

  File? _imageFile;
  String _latitude = '';
  String _longitude = '';
  bool _isLoading = false;

  Future<void> _ambilFotoDanLokasi() async {
    setState(() => _isLoading = true);
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) throw 'Layanan GPS tidak aktif.';

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) throw 'Izin lokasi ditolak.';
      }

      Position position = await Geolocator.getCurrentPosition();
      final ImagePicker picker = ImagePicker();
      final XFile? photo = await picker.pickImage(source: ImageSource.camera);

      if (photo != null) {
        setState(() {
          _imageFile = File(photo.path);
          _latitude = position.latitude.toString();
          _longitude = position.longitude.toString();
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: Colors.redAccent),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _submitLaporan() async {
    if (!_formKey.currentState!.validate()) return;
    if (_imageFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Wajib mengambil bukti foto & GPS!'), backgroundColor: Colors.orangeAccent),
      );
      return;
    }

    final note = {
      'title': _titleController.text,
      'content': _descController.text,
      'latitude': _latitude,
      'longitude': _longitude,
      'image_path': _imageFile!.path,
    };

    await DatabaseHelper.insertNote(note);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Laporan berhasil dikirim!'), backgroundColor: Colors.green),
    );

    _titleController.clear();
    _descController.clear();
    setState(() {
      _imageFile = null;
      _latitude = '';
      _longitude = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF028090);

    return Scaffold(
      backgroundColor: const Color(0xFFF0F4F5),
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Dashboard', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w400)),
            Text('PORTAL LAPORAN', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 1.1)),
          ],
        ),
        backgroundColor: primaryColor,
        elevation: 0,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12.0),
            child: CircleAvatar(
              backgroundColor: Colors.white.withOpacity(0.2),
              child: IconButton(
                icon: const Icon(Icons.history_toggle_off_rounded, color: Colors.white),
                onPressed: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => const RiwayatPage()));
                },
              ),
            ),
          )
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(primaryColor)))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Buat Laporan Baru', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF114B5F))),
                    const SizedBox(height: 4),
                    Text('Sertakan bukti foto kamera dan koordinat lokasi', style: TextStyle(fontSize: 13, color: Colors.grey[600])),
                    const SizedBox(height: 24),
                    
                    // Input Judul
                    TextFormField(
                      controller: _titleController,
                      decoration: InputDecoration(
                        labelText: 'Judul Kejadian',
                        filled: true,
                        fillColor: Colors.white,
                        prefixIcon: const Icon(Icons.edit_document, color: primaryColor),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                      ),
                      validator: (v) => v == null || v.isEmpty ? 'Judul tidak boleh kosong' : null,
                    ),
                    const SizedBox(height: 16),
                    
                    // Input Deskripsi
                    TextFormField(
                      controller: _descController,
                      maxLines: 4,
                      decoration: InputDecoration(
                        labelText: 'Deskripsi Detail',
                        filled: true,
                        fillColor: Colors.white,
                        prefixIcon: const Icon(Icons.notes_rounded, color: primaryColor),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                      ),
                      validator: (v) => v == null || v.isEmpty ? 'Deskripsi tidak boleh kosong' : null,
                    ),
                    const SizedBox(height: 20),
                    
                    // Frame Bukti Foto Modern
                    Container(
                      width: double.infinity,
                      height: 220,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 4))],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: _imageFile != null
                            ? Stack(
                                fit: StackFit.expand,
                                children: [
                                  Image.file(_imageFile!, fit: BoxFit.cover),
                                  Container(color: Colors.black.withOpacity(0.2)),
                                  Positioned(
                                    bottom: 12, left: 12,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                      decoration: BoxDecoration(color: Colors.black.withOpacity(0.6), borderRadius: BorderRadius.circular(12)),
                                      child: const Row(
                                        children: [
                                          Icon(Icons.g_mobiledata, color: Colors.greenAccent, size: 18),
                                          SizedBox(width: 4),
                                          Text('GPS LOCKED', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                                        ],
                                      ),
                                    ),
                                  )
                                ],
                              )
                            : Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.camera_enhance_rounded, size: 48, color: primaryColor.withOpacity(0.4)),
                                  const SizedBox(height: 12),
                                  Text('Belum Ada Bukti Foto', style: TextStyle(color: Colors.grey[500], fontSize: 13, fontWeight: FontWeight.w500)),
                                ],
                              ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    
                    // Kordinat Box
                    if (_latitude.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(color: primaryColor.withOpacity(0.1), borderRadius: BorderRadius.circular(14)),
                        child: Row(
                          children: [
                            const Icon(Icons.location_on, color: primaryColor, size: 18),
                            const SizedBox(width: 8),
                            Text('Koordinat: $_latitude, $_longitude', style: const TextStyle(fontSize: 12, color: primaryColor, fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ),
                    const SizedBox(height: 24),
                    
                    // Tombol Ambil Data
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.add_a_photo, size: 20),
                        label: const Text('AMBIL FOTO & DATA GPS', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 0.5)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFE0F2F1),
                          foregroundColor: primaryColor,
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        onPressed: _ambilFotoDanLokasi,
                      ),
                    ),
                    const SizedBox(height: 12),
                    
                    // Tombol Kirim
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryColor,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          elevation: 3,
                          shadowColor: primaryColor.withOpacity(0.3),
                        ),
                        onPressed: _submitLaporan,
                        child: const Text('KIRIM LAPORAN SEKARANG', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}