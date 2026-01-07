import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

import '../models/bacaan_model.dart';
import '../controllers/hasil_bacaan_controller.dart';

class CekUlangDetailPage extends StatefulWidget {
  const CekUlangDetailPage({super.key});

  @override
  State<CekUlangDetailPage> createState() => _CekUlangDetailPageState();
}

class _CekUlangDetailPageState extends State<CekUlangDetailPage> {
  late Bacaan bacaan;
  final HasilBacaanController c = Get.find();
  //final HasilBacaanController c = Get.put(HasilBacaanController());

  final TextEditingController angkaLaluC = TextEditingController();
  final TextEditingController angkaIniC = TextEditingController();
  final TextEditingController pemakaianC = TextEditingController();
  final TextEditingController ketC = TextEditingController();

  File? _fotoBaru;

  final List<String> presetKet = [
    'Normal',
    'Meter rusak',
    'Foto ulang',
    'Angka diragukan',
    'Cek lapangan ulang',
  ];

  @override
  void initState() {
    super.initState();
    bacaan = Get.arguments as Bacaan;

    angkaLaluC.text = bacaan.lalu.toString();
    angkaIniC.text = bacaan.ini.toString();
    ketC.text = bacaan.ket ?? '';

    angkaIniC.addListener(hitungPemakaian);
    hitungPemakaian();
  }

  @override
  void dispose() {
    angkaLaluC.dispose();
    angkaIniC.dispose();
    pemakaianC.dispose();
    ketC.dispose();
    super.dispose();
  }

  void hitungPemakaian() {
    final lalu = double.tryParse(angkaLaluC.text) ?? 0;
    final ini = double.tryParse(angkaIniC.text) ?? 0;
    final pakai = ini - lalu;
    pemakaianC.text = pakai >= 0 ? pakai.toStringAsFixed(0) : "0";
  }

  Future<void> ambilFoto() async {
    final picker = ImagePicker();
    final img = await picker.pickImage(source: ImageSource.camera);

    if (img != null) {
      setState(() {
        _fotoBaru = File(img.path);
      });
    }
  }

  Future<String> savePhotoRecheck(String nopel, String periode) async {
    final Directory appDir = await getApplicationDocumentsDirectory();
    final Directory folder = Directory('${appDir.path}/cek_ulang/$periode');

    if (!await folder.exists()) {
      await folder.create(recursive: true);
    }

    final String filename =
        'CEKULANG_${nopel}_${DateTime.now().millisecondsSinceEpoch}.jpg';

    final String filePath = path.join(folder.path, filename);

    await _fotoBaru!.copy(filePath);

    await Permission.storage.request();

    return filePath;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Cek Ulang - ${bacaan.nopel}"),
        backgroundColor: Colors.orange,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ================= DATA PELANGGAN =================
            Text(
              bacaan.nama ?? '-',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            Text(bacaan.alamat ?? '-'),

            const SizedBox(height: 16),

            // ================= FOTO =================
            Center(
              child: _fotoBaru != null
                  ? Image.file(_fotoBaru!, height: 200)
                  : (bacaan.photopath != null &&
                          File(bacaan.photopath!).existsSync())
                      ? Image.file(File(bacaan.photopath!), height: 200)
                      : Container(
                          height: 200,
                          color: Colors.grey[300],
                          child: const Center(
                            child: Text("Tidak ada foto"),
                          ),
                        ),
            ),

            const SizedBox(height: 12),

            Center(
              child: ElevatedButton.icon(
                onPressed: ambilFoto,
                icon: const Icon(Icons.camera_alt),
                label: const Text("Ambil Foto Ulang"),
              ),
            ),

            const SizedBox(height: 20),

            // ================= INPUT =================
            TextField(
              controller: angkaLaluC,
              enabled: false,
              decoration: const InputDecoration(
                labelText: "Angka Lalu",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 16),

            TextField(
              controller: angkaIniC,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Angka Meter (INI)",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 16),

            TextField(
              controller: pemakaianC,
              enabled: false,
              decoration: const InputDecoration(
                labelText: "Pemakaian (m³)",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 16),

            DropdownMenu<String>(
              controller: ketC,
              hintText: "Keterangan",
              dropdownMenuEntries: presetKet
                  .map((e) => DropdownMenuEntry(value: e, label: e))
                  .toList(),
            ),

            const SizedBox(height: 30),

            // ================= SIMPAN =================
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  padding: const EdgeInsets.all(14),
                ),
                child: const Text("SIMPAN PERUBAHAN"),
                onPressed: () async {
                  try {
                    final ini =
                        double.tryParse(angkaIniC.text) ?? bacaan.ini;

                    if (ini < bacaan.lalu) {
                      Get.snackbar(
                        "Error",
                        "Angka meter tidak boleh lebih kecil",
                        backgroundColor: Colors.red,
                        colorText: Colors.white,
                      );
                      return;
                    }

                    String? photoPath = bacaan.photopath;

                    if (_fotoBaru != null) {
                      photoPath = await savePhotoRecheck(
                          bacaan.nopel!, bacaan.periode!);
                    }

                    final now = DateTime.now();

                    final updated = bacaan.copyWith(
                      ini: ini,
                      ket: ketC.text,
                      photopath: photoPath,
                      tglbaca: DateFormat('yyyy-MM-dd').format(now),
                      waktu: DateFormat('HH:mm').format(now),
                      isUploaded: 0, // 🔴 wajib upload ulang
                    );

                    final ok = await c.updateBacaan(updated);

                    Get.back(result: ok);
                  } catch (e) {
                    Get.snackbar(
                      "Gagal",
                      "Update cek ulang gagal",
                      backgroundColor: Colors.red,
                      colorText: Colors.white,
                    );
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
