import 'dart:convert';
//import 'package:baca_meter_online/helpers/database_helper.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:baca_meter_online/helpers/app_preference.dart';
import 'package:intl/intl.dart';
import '../controllers/database_controllers.dart';

class SinkronisasiDataPage extends StatefulWidget {
  const SinkronisasiDataPage({super.key});

  @override
  State<SinkronisasiDataPage> createState() => _SinkronisasiDataPageState();
}

class _SinkronisasiDataPageState extends State<SinkronisasiDataPage> {
  bool loading = false;

  bool saving = false;
  List<dynamic> dataMasterMeter = [];
  final db = DatabaseController();
String namaPetugas = "";
  String baseUrl = "";
  String periode=DateFormat('yyyyMM').format(DateTime.now());
   TextEditingController hostController = TextEditingController();
  TextEditingController petugasController = TextEditingController();

    Future<void> loadPreference() async {
    namaPetugas = await AppPreferences.getNamaUser() ?? "";
    baseUrl = await AppPreferences.getServerUrl() ?? "";

    hostController.text = baseUrl;
    petugasController.text = namaPetugas;

    if (mounted) setState(() {});
  }
 @override
  void initState() {
    super.initState();
    loadPreference();
  }

  @override
  void dispose() {
    hostController.dispose();
    petugasController.dispose();
    super.dispose();
  }

  // ============================================================
  // 🔥 HAPUS DATA LAMA
  // ============================================================
  Future<void> deleteOldData() async {
    await db.deleteAllMaster();//("master", "1 = 1", []);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Data lama berhasil dihapus")),
    );
  }

  // ============================================================
  // 🔥 SIMPAN DATA BARU KE SQLITE
  // ============================================================
  Future<void> saveToLocalDatabase() async {
    if (dataMasterMeter.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Tidak ada data untuk disimpan")),
      );
      return;
    }

    setState(() => saving = true);

    try {
      await db.insertMasterBulk(dataMasterMeter);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Data berhasil disimpan ke lokal")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error saat menyimpan: $e")),
      );
    }

    setState(() => saving = false);

  }

  // ============================================================
  // 🔥 DOWNLOAD DATA DARI API
  // ============================================================
  Future<void> downloadMasterMeter() async {
    setState(() => loading = true);

    try {
      final url = Uri.parse(
          "http://$baseUrl/pis.billing.webapi/api/cater/databacaan?namacater=$namaPetugas&periode=$periode");

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);

        final List<dynamic> list = json["Data"] ?? [];

        setState(() {
          dataMasterMeter = list;
          loading = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Download berhasil")),
        );
      } else {
        throw Exception("Gagal mengambil data");
      }
    } catch (e) {
      setState(() => loading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }
  }

  // ============================================================
  // 🔥 BUILD PAGE
  // ============================================================
  @override
  Widget build(BuildContext context) {
  return Scaffold(
      appBar: AppBar(title: const Text("Sinkronisasi Data")),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Informasi Koneksi
              const Text(
                "Informasi Koneksi",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 8),

              TextField(
                readOnly: true,
                controller: hostController,
                decoration: const InputDecoration(
                  labelText: "API Host / URI",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                readOnly: true,
                controller: petugasController,
                decoration: const InputDecoration(
                  labelText: "Kode Petugas",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),

              // Tombol Download
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.download),
                  label: const Text("Download Master Meter"),
                  onPressed: loading ? null : downloadMasterMeter,
                ),
              ),
              const SizedBox(height: 12),

              // Tombol Simpan dan Hapus
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.save),
                      label: saving
                          ? const Text("Menyimpan...")
                          : const Text("Simpan"),
                      onPressed: saving ? null : saveToLocalDatabase,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.delete),
                      label: const Text("Hapus Data Lama"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                      ),
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (context) {
                            return AlertDialog(
                              title: const Text("Konfirmasi"),
                              content: const Text(
                                  "Anda yakin ingin menghapus semua data lama?"),
                              actions: [
                                TextButton(
                                  child: const Text("Batal"),
                                  onPressed: () => Navigator.pop(context),
                                ),
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.red),
                                  child: const Text("Hapus"),
                                  onPressed: () async {
                                    Navigator.pop(context);
                                    await deleteOldData();
                                  },
                                ),
                              ],
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              Expanded(
                child: loading
                    ? const Center(child: CircularProgressIndicator())
                    : ListView.builder(
                        itemCount: dataMasterMeter.length,
                        itemBuilder: (context, index) {
                          final item = dataMasterMeter[index];
                          return Card(
                            child: ListTile(
                              leading:
                                  CircleAvatar(child: Text("${index + 1}")),
                              title: Text(
                                  "${item['nopel']} - ${item['nama'] ?? ''}"),
                              subtitle: Text(item['alamat'] ?? "-"),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

}
