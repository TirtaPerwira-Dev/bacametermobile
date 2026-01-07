import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:io';

import '../controllers/hasil_bacaan_controller.dart';

class HasilBacaanPage extends StatefulWidget {
  const HasilBacaanPage({super.key});

  @override
  State<HasilBacaanPage> createState() => _HasilBacaanPageState();
}

class _HasilBacaanPageState extends State<HasilBacaanPage> {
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
        title: const Text("Hasil Bacaan"),
        backgroundColor: Colors.blueAccent,
        actions: [
          Obx(() => IconButton(
                tooltip: "Upload Semua",
                icon: c.isUploading.value
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.cloud_upload),
                onPressed:
                    c.isUploading.value ? null : c.uploadAll,
              )),
        ],
      ),

      // 🔥 SATU Obx SAJA
      body: Obx(() {
        if (c.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (c.listBacaan.isEmpty) {
          return const Center(child: Text("Belum ada bacaan"));
        }

        return ListView.builder(
          itemCount: c.listBacaan.length,
          itemBuilder: (context, i) {
            final b = c.listBacaan[i];
            final pemakaian = (b.ini ?? 0) - (b.lalu ?? 0);
            final isUploadingItem =
                c.uploadingId == b.id;

            return Card(
              margin: const EdgeInsets.symmetric(
                  horizontal: 10, vertical: 6),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // FOTO
                    b.photopath != null &&
                            File(b.photopath!).existsSync()
                        ? Image.file(
                            File(b.photopath!),
                            width: 80,
                            height: 80,
                            fit: BoxFit.cover,
                          )
                        : Container(
                            width: 80,
                            height: 80,
                            color: Colors.grey[300],
                            child: const Icon(Icons.image,
                                size: 40),
                          ),

                    const SizedBox(width: 12),

                    // DETAIL
                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Text(
                            "${b.nopel ?? ''} | ${b.nama ?? ''}",
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold),
                          ),
                          Text("Alamat: ${b.alamat ?? '-'}"),
                          Text(
                              "Lalu: ${b.lalu ?? 0} → ${b.ini ?? 0}"),
                          Text(
                            "Pemakaian: $pemakaian m³",
                            style:
                                const TextStyle(color: Colors.blue),
                          ),
                        ],
                      ),
                    ),

                    // 🔥 STATUS / UPLOAD
                    if (b.isUploaded == 1)
                      const Icon(Icons.check_circle,
                          color: Colors.green)
                    else if (isUploadingItem)
                      const SizedBox(
                        width: 28,
                        height: 28,
                        child:
                            CircularProgressIndicator(strokeWidth: 2),
                      )
                    else
                      IconButton(
                        icon: const Icon(Icons.cloud_upload),
                        color: Colors.blue,
                        onPressed: () async {
                          c.uploadingId = b.id!;
                          final ok = await c.uploadSingle(b);
                          c.uploadingId = -1;

                          Get.snackbar(
                            ok ? "Sukses" : "Gagal",
                            ok
                                ? "Bacaan ${b.nopel} berhasil diupload"
                                : "Upload bacaan ${b.nopel} gagal",
                            backgroundColor:
                                ok ? Colors.green : Colors.red,
                            colorText: Colors.white,
                          );
                        },
                      ),
                  ],
                ),
              ),
            );
          },
        );
      }),
    );
  }
}

