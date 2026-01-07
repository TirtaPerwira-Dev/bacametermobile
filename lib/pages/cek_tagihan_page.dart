import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/cek_tagihan_controller.dart';

class CekTagihanPage extends StatelessWidget {
  CekTagihanPage({super.key});

  final controller = Get.put(CekTagihanController());
  final nolanggC = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cek Tagihan Pelanggan'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            /// INPUT
            TextField(
              controller: nolanggC,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Nomor Langganan',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 12),

            /// BUTTON
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () =>
                    controller.cekTagihan(nolanggC.text),
                child: const Text('Cek Tagihan'),
              ),
            ),

            const SizedBox(height: 16),

            /// RESULT
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                if (controller.errorMessage.isNotEmpty) {
                  return Center(
                    child: Text(
                      controller.errorMessage.value,
                      style: const TextStyle(
                        color: Colors.red,
                      ),
                    ),
                  );
                }

                final response = controller.data.value;
                if (response == null ||
                    response.dataTagihan.isEmpty) {
                  return const Center(
                    child: Text('Data belum tersedia'),
                  );
                }

                /// LIST TAGIHAN (MULTI PERIODE)
                return ListView.builder(
                  itemCount: response.dataTagihan.length,
                  itemBuilder: (context, index) {
                    final item =
                        response.dataTagihan[index];

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        title: Text(
                          item.namaPelanggan,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Text('Periode : ${item.periode}'),
                            Text('Alamat : ${item.alamat}'),
                            Text('Pakai   : ${item.pakai} m³'),
                            Text('Denda   : Rp ${item.denda}'),
                          ],
                        ),
                        trailing: Text(
                          'Rp ${item.totalPlusDenda}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    );
                  },
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
