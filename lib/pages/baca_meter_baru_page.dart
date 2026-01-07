import 'package:flutter/material.dart';
import 'package:get/get.dart';

class BacaMeterBaruPage extends StatelessWidget {
  const BacaMeterBaruPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Baca Meter Baru')),
      body: Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('halaman bacaan'),
          const SizedBox(height:20),
          ElevatedButton(
              onPressed:()=>Get.offAllNamed('/dashboard'),
              child: const Text('Kembali ke Dashboard'),
          )
        ],),
      ),
    );
  }
}
