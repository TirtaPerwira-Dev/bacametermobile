import 'package:baca_meter_online/pages/detail_bacameter_page.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/database_controllers.dart';
import 'qr_scan_page.dart';

class BacaMeterPage extends StatefulWidget {
  const BacaMeterPage({super.key});

  @override
  State<BacaMeterPage> createState() => _BacaMeterPageState();
}

class _BacaMeterPageState extends State<BacaMeterPage> {
  final DatabaseController controller = Get.put(DatabaseController());
  final TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    controller.getPelangganWithStatus(); // 🔹 Load data saat pertama kali dibuka
     controller.loadPeriodeList();
    // controller.filteredList.assignAll(controller.masterList); 
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Baca Meter Baru'),
        backgroundColor: Colors.blueAccent,
        actions: [
          // 🔹 Tombol export database
    IconButton(
      icon: const Icon(Icons.download),
      tooltip: 'Export Database',
      onPressed: () async {
        await controller.exportDatabase();
      },
    ),
          IconButton(
            icon: const Icon(Icons.qr_code_scanner),
            onPressed: () async {
              final result = await Get.to(() => QRScanPage());

              if (result != null && result.isNotEmpty) {
                searchController.text = result;
                controller.filterPelanggan(result);
              } else {
                // 🔹 Jika user batal scan, tampilkan semua data lagi
                controller.filteredList.clear();
                controller.getPelangganWithStatus();
              }
            },
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        // Pilih list mana yang aktif
        final list = controller.filteredList.isNotEmpty
            ? controller.filteredList
            : controller.masterList;

        if (list.isEmpty) {
          return const Center(child: Text('Belum ada data pelanggan'));
        }

        return Column(
          children: [

                 // 🔹 TextField untuk pencarian Nopel
      Padding(
        padding: const EdgeInsets.all(8.0),
        child: TextField(
          controller: searchController,
          keyboardType: TextInputType.number,
          
          decoration: InputDecoration(
            labelText: 'Cari No. Pelanggan (Nopel)',
            prefixIcon: const Icon(Icons.search),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          onChanged: (value) {
            controller.filterByNopel(value); // 🔸 filter langsung berdasarkan input
          },
        ),
      ),
            // 🔹 Filter Dropdown
            // 🔹 Filter Dropdown FIX
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                 // 🔸 Dropdown Periode
                Expanded(
                  child: Obx(() {
                    final periodeSet = controller.masterList
                        .map((e) => e.periode)
                        .where((r) => r != null && r.isNotEmpty)
                        .toSet();

                    final periodeList = ['Semua Periode', ...periodeSet];

                    // Pastikan value valid
                    if (!periodeList.contains(controller.filterPeriode.value)) {
                      controller.filterPeriode.value = 'Semua Periode';
                    }

                    return DropdownButton<String>(
                      isExpanded: true,
                      value: controller.filterPeriode.value,
                      items: periodeList
                          .map((periode) => DropdownMenuItem(
                                value: periode,
                                child: Text(periode),
                              ))
                          .toList(),
                      onChanged: (val) {
                        controller.filterPeriode.value = val!;
                        controller.applyFilter();
                      },
                    );
                  }),
                ),
                // 🔸 Dropdown Status
                Expanded(
                  child: DropdownButton<String>(
                    isExpanded: true,
                    value: controller.filterStatus.value,
                    items: ['Semua', 'Sudah dibaca', 'Belum dibaca']
                        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (val) {
                      controller.filterStatus.value = val!;
                      controller.applyFilter();
                    },
                  ),
                ),
                const SizedBox(width: 10),

                // 🔸 Dropdown Rayon
                Expanded(
                  child: Obx(() {
                    final rayonSet = controller.masterList
                        .map((e) => e.rayon)
                        .where((r) => r != null && r.isNotEmpty)
                        .toSet();

                    final rayonList = ['Semua Rayon', ...rayonSet];

                    // Pastikan value valid
                    if (!rayonList.contains(controller.filterRayon.value)) {
                      controller.filterRayon.value = 'Semua Rayon';
                    }

                    return DropdownButton<String>(
                      isExpanded: true,
                      value: controller.filterRayon.value,
                      items: rayonList
                          .map((rayon) => DropdownMenuItem(
                                value: rayon,
                                child: Text(rayon),
                              ))
                          .toList(),
                      onChanged: (val) {
                        controller.filterRayon.value = val!;
                        controller.applyFilter();
                      },
                    );
                  }),
                ),
                const SizedBox(width: 10),

               
              ],
            ),
          ),

            
            // 🔹 List pelanggan
            Expanded(
              child: ListView.builder(
                itemCount: list.length,
                itemBuilder: (context, index) {
                  final pelanggan = list[index];
                  final bool isSudah = pelanggan.statusBacaan == true;
                  final String statusLabel =
                      isSudah ? 'Sudah Dibaca' : 'Belum Dibaca';

                  return Card(
                    margin:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor:
                            isSudah ? Colors.green : Colors.red,
                        child: Icon(
                          isSudah ? Icons.check : Icons.water_drop,
                          color: Colors.white,
                        ),
                      ),
                      title: Text(
                       '${pelanggan.nopel}|'+ pelanggan.nama ?? 'Nama tidak tersedia',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        '${pelanggan.alamat ?? '-'}\nRayon: ${pelanggan.rayon ?? '-'}',
                      ),
                      trailing: Text(
                        statusLabel,
                        style: TextStyle(
                          color: isSudah ? Colors.green : Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      onTap: () async {
  final result = await Get.to(
    () => const DetailBacaMeterPage(),
    arguments: pelanggan,
  );

  if (result == true) {
    Get.snackbar(
      'Berhasil',
      'Data meteran berhasil disimpan',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green,
      colorText: Colors.white,
      margin: const EdgeInsets.all(12),
      icon: const Icon(Icons.check_circle, color: Colors.white),
    );

    // refresh list
    controller.getPelangganWithStatus();
  }
},

                    ),
                  );
                },
              ),
            ),
          ],
        );
      }),
    );
  }
}
