import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../controllers/database_controllers.dart';
import '../models/bacaan_model.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:baca_meter_online/helpers/app_preference.dart';
import 'package:path/path.dart' as path;
import 'package:image_gallery_saver_plus/image_gallery_saver_plus.dart';
import 'dart:typed_data';
import 'package:permission_handler/permission_handler.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';

class DetailBacaMeterPage extends StatefulWidget {
  const DetailBacaMeterPage({super.key});

  @override
  State<DetailBacaMeterPage> createState() => _DetailBacaMeterPageState();
}

class _DetailBacaMeterPageState extends State<DetailBacaMeterPage> {
  final TextEditingController periodeController = TextEditingController();
  final TextEditingController angkaLaluController = TextEditingController();
  final TextEditingController angkaMeterController = TextEditingController();
  final TextEditingController pemakaianController = TextEditingController();
  final TextEditingController keteranganController = TextEditingController();
    double? latitude;
    double? longitude;
    double? accuracy;

  File? _fotoBacameter;

  final List<String> presetKeterangan = [
    'NORMAL',
    'REPOSISI WATER METER',
    'TINGGI BOCOR',
    'METER BARU',
    'SUDAH METERISASI',
    'JARANG PAKAI', 
    'JARANG DI TEMPATI',
    'RUMAH KOSONG',
    'DIKUNCI RUMAH KOSONG',
    'DIKUNCI DI HUNI',
    'TERTIMBUN ',
    'METER MATI',
    'ANGKA TURUN ',
    'METER RUSAK',
    'BURAM',
    'HAJATAN',
    'TINGGI PEMAKAIAN',
    'LAINNYA'
  ];

  late DatabaseController db;
  String namaPetugas = "";
  String baseUrl = "";

  double angkaLalu = 0.0;
  late final pelanggan;

  @override
  void initState() {
    super.initState();
    db = Get.find<DatabaseController>();
    pelanggan = Get.arguments;

    // Periode default
    final now = DateTime.now();
    periodeController.text =
        "${now.year}${now.month.toString().padLeft(2, '0')}";

    // Angka lalu
    angkaLalu = toDoubleSafe(pelanggan.lalu);
    angkaLaluController.text = angkaLalu.toStringAsFixed(0);

    // Listener hitung pemakaian
    angkaMeterController.addListener(hitungPemakaian);

    loadPreference();
  }

  @override
  void dispose() {
    periodeController.dispose();
    angkaLaluController.dispose();
    angkaMeterController.dispose();
    pemakaianController.dispose();
    keteranganController.dispose();
    super.dispose();
  }
Future<void> _getCurrentLocation() async {
  bool serviceEnabled;
  LocationPermission permission;

  serviceEnabled = await Geolocator.isLocationServiceEnabled();
  if (!serviceEnabled) {
    Get.snackbar("GPS", "Location service belum aktif");
    return;
  }

  permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
  }

  if (permission == LocationPermission.deniedForever) {
    Get.snackbar("GPS", "Izin lokasi ditolak permanen");
    return;
  }

  final position = await Geolocator.getCurrentPosition(
    desiredAccuracy: LocationAccuracy.high,
  );

  // Validasi akurasi
  if (position.accuracy > 20) {
    Get.snackbar(
      "GPS",
      "Akurasi GPS lemah (${position.accuracy.toStringAsFixed(1)} m), tunggu sinyal stabil",
    );
    return;
  }

  setState(() {
    latitude = position.latitude;
    longitude = position.longitude;
    accuracy = position.accuracy;
  });
}

  void hitungPemakaian() {
    final ini = double.tryParse(angkaMeterController.text) ?? 0.0;
    final pakai = ini - angkaLalu;

    pemakaianController.text =
        pakai >= 0 ? pakai.toStringAsFixed(0) : "0";
  }

  double toDoubleSafe(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  Future<void> loadPreference() async {
    namaPetugas = await AppPreferences.getNamaUser() ?? "";
    baseUrl = await AppPreferences.getServerUrl() ?? "";
    setState(() {});
  }

  Future<void> _takePhoto() async {
   // 1️⃣ TAMPILKAN LOADING
  Get.dialog(
    const Center(child: CircularProgressIndicator()),
    barrierDismissible: false,
  );

  // 2️⃣ AMBIL GPS
  await _getCurrentLocation();

  // 3️⃣ TUTUP LOADING
  Get.back();

  // 4️⃣ VALIDASI GPS
  if (latitude == null || longitude == null) {
    Get.snackbar("GPS", "Lokasi belum didapatkan");
    return;
  }

  // 5️⃣ AMBIL FOTO
  final picker = ImagePicker();
  final pickedFile = await picker.pickImage(
    source: ImageSource.camera,
    imageQuality: 100, // biar compress yang kontrol
  );

  if (pickedFile != null) {
    File original = File(pickedFile.path);

    // 6️⃣ COMPRESS
    File compressed = await compressImage(original);

    setState(() {
      _fotoBacameter = compressed;
    });
  }
  }
Future<File> compressImage(File file) async {
  final dir = await getTemporaryDirectory();
  final targetPath =
      '${dir.path}/compressed_${DateTime.now().millisecondsSinceEpoch}.jpg';

  final result = await FlutterImageCompress.compressAndGetFile(
    file.absolute.path,
    targetPath,
    quality: 70,          // 🔥 60–75 ideal untuk meter
    minWidth: 1280,       // cukup buat angka jelas
    minHeight: 1280,
    format: CompressFormat.jpeg,
  );

  if (result == null) {
    throw Exception("Gagal compress foto");
  }

  return File(result.path);
}

  Future<String> savePhoto(String nopel, String periode) async {
    if (_fotoBacameter == null) throw Exception("Foto kosong");

    final Directory appDir = await getApplicationDocumentsDirectory();
    final Directory folderPeriode = Directory('${appDir.path}/$periode');

    if (!await folderPeriode.exists()) {
      await folderPeriode.create(recursive: true);
    }

    final String filePath = path.join(folderPeriode.path, '$nopel.jpg');
    final File localFile = File(filePath);
    if (await localFile.exists()) {
    await localFile.delete();
  }
  
    await _fotoBacameter!.copy(filePath);

    await Permission.storage.request();
    await Permission.photos.request();
    await Permission.mediaLibrary.request();

    Uint8List bytes = await File(filePath).readAsBytes();

    await ImageGallerySaverPlus.saveImage(
      bytes,
      name: "BacaMeter_${nopel}_${periode}_${DateTime.now().millisecondsSinceEpoch}",
      quality: 90,
    );

    return filePath;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('No Langganan - ${pelanggan.nopel}'),
        backgroundColor: Colors.blueAccent,
      ),
      body: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        child: Column(
          children: [
            Text(
              pelanggan.nama ?? '-',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 40),

            _fotoBacameter == null
                ? Container(
                    height: 200,
                    width: double.infinity,
                    color: Colors.grey[300],
                    child: const Center(child: Text("Belum ada foto")),
                  )
                : Image.file(_fotoBacameter!,
                    height: 200, fit: BoxFit.cover),
if (latitude != null && longitude != null) ...[
      const SizedBox(height: 8),
      Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.blue.shade50,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("📍 Latitude  : ${latitude!.toStringAsFixed(7)}"),
            Text("📍 Longitude : ${longitude!.toStringAsFixed(7)}"),
            if (accuracy != null)
              Text("🎯 Akurasi   : ${accuracy!.toStringAsFixed(1)} m"),
          ],
        ),
      ),
    ],

    const SizedBox(height: 12),
            const SizedBox(height: 12),

            ElevatedButton.icon(
              onPressed: _takePhoto,
              icon: const Icon(Icons.camera_alt),
              label: const Text("Ambil Foto Meteran"),
            ),

            const SizedBox(height: 20),

            TextField(
              controller: periodeController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Periode (YYYYMM)',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            TextField(
              controller: angkaLaluController,
              enabled: false,
              decoration: const InputDecoration(
                labelText: 'Angka Lalu',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            TextField(
              controller: angkaMeterController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Angka Meter (INI)',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            TextField(
              controller: pemakaianController,
              enabled: false,
              decoration: const InputDecoration(
                labelText: 'Pemakaian (m³)',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            DropdownMenu<String>(
              width: MediaQuery.of(context).size.width - 32,
              controller: keteranganController,
              hintText: "Pilih atau ketik keterangan",
                textStyle: const TextStyle(
                fontSize: 11, // 🔥 perkecil font input
              ),
              dropdownMenuEntries: presetKeterangan
                  .map((e) => DropdownMenuEntry(
                    value: e, 
                    label: e,
                    style: ButtonStyle(
                      padding: MaterialStateProperty.all(
                        const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                      ),
                      textStyle: MaterialStateProperty.all(
                        const TextStyle(fontSize: 12),
                      ),
                    ),
                    ))
                  .toList(),

                  
            ),

            const SizedBox(height: 24),

            ElevatedButton(
              style:
                  ElevatedButton.styleFrom(backgroundColor: Colors.green),
              child: const Text("SIMPAN"),
              onPressed: () async {
                try {
                  if (_fotoBacameter == null) {
                    Get.snackbar("Error", "Foto belum diambil");
                    return;
                  }

                  if (angkaMeterController.text.isEmpty) {
                    Get.snackbar("Error", "Angka meter belum diisi");
                    return;
                  }

                  final ini =
                      toDoubleSafe(angkaMeterController.text);

                  if (ini < angkaLalu) {
                    Get.snackbar(
                      "Error",
                      "Angka meter tidak boleh lebih kecil dari angka lalu",
                    );
                    return;
                  }

                  final photoPath = await savePhoto(
                      pelanggan.nopel, periodeController.text);

                  final now = DateTime.now();
                  final bacaan = Bacaan(
                    id: pelanggan.id,
                    nopel: pelanggan.nopel,
                    nama: pelanggan.nama,
                    alamat: pelanggan.alamat,
                    lalu: angkaLalu,
                    ini: ini,
                    cater: namaPetugas,
                    rayon: pelanggan.rayon,
                    status: int.tryParse(
                            pelanggan.statusPelanggan.toString()) ??
                        0,
                    tglbaca:
                        DateFormat('yyyy-MM-dd').format(now),
                    waktu: DateFormat('HH:mm').format(now),
                    periode: periodeController.text,
                    ket: keteranganController.text,
                    photopath: photoPath,
                    lati: latitude,
                    longi: longitude,
                    
                  );

                  await db.insertBacaan(bacaan);
                  await db.getPelangganWithStatus();
                  Get.rawSnackbar(
                  message: '✅ Data meteran berhasil disimpan',
                  backgroundColor: Colors.green,
                  margin: EdgeInsets.all(16),
                  borderRadius: 8,
                  snackPosition: SnackPosition.TOP,
                );

                } catch (e,stack) {
                  Get.snackbar(
                      "Gagal",  e.toString(),
                snackPosition: SnackPosition.BOTTOM,
                duration: const Duration(seconds: 5),);
                }
              },
            )
          ],
        ),
      ),
    );
  }
}
