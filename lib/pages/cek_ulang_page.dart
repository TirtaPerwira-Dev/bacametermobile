import 'dart:io';

import 'package:baca_meter_online/controllers/hasil_bacaan_controller.dart';
import 'package:baca_meter_online/pages/cek_ulang_detail_page.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CekUlangPage extends StatefulWidget {
  const CekUlangPage({super.key});

  @override
  State<CekUlangPage> createState() => _CekUlangPageState();
}

class _CekUlangPageState extends State<CekUlangPage> {
  final HasilBacaanController c = Get.put(HasilBacaanController());

  @override
  void initState() {
    super.initState();
    c.loadBacaan();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Cek Ulang Bacaan"),
        backgroundColor: Colors.orange,
      ),
      body: Obx(() {
        if (c.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (c.listBacaan.isEmpty) {
          return const Center(child: Text("Tidak ada data cek ulang"));
        }

        return ListView.builder(
          itemCount: c.listBacaan.length,
          itemBuilder: (context, i) {
            final b = c.listBacaan[i];
            final pemakaian = (b.ini ?? 0) - (b.lalu ?? 0);

            return Card(
              margin: const EdgeInsets.all(10),
              child: ListTile(
                // ✅ TAP → DETAIL PAGE
                onTap: () async {
                  final result = await Get.to(
                    () => const CekUlangDetailPage(),
                    arguments: b,
                  );

                  // 🔄 refresh list kalau ada update
                  if (result == true) {
                    c.loadBacaan();
                  }
                },

                leading: b.photopath != null &&
                        File(b.photopath!).existsSync()
                    ? Image.file(
                        File(b.photopath!),
                        width: 56,
                        height: 56,
                        fit: BoxFit.cover,
                      )
                    : const Icon(Icons.image, size: 40),

                title: Text(
                  "${b.nopel} | ${b.nama}",
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),

                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Lalu: ${b.lalu} → ${b.ini}"),
                    Text("Pemakaian: $pemakaian m³"),
                  ],
                ),

                trailing: const Icon(Icons.chevron_right),
              ),
            );
          },
        );
      }),
    );
  }
}
