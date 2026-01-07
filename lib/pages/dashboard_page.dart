import 'package:flutter/material.dart';
import 'package:get/get.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> menuItems = [
  {'title': 'Baca Meter Baru', 'icon': Icons.water_drop, 'route': '/bacameter'},
  {'title': 'Upload Bacaan', 'icon': Icons.history, 'route': '/hasil-bacaan'},
  {'title': 'Lokasi Pelanggan', 'icon': Icons.map, 'route': '/lokasi-pelanggan'},
  {'title': 'Download Bacaan', 'icon': Icons.sync, 'route': '/sinkronisasi-data'},
  {'title': 'Cek Ulang', 'icon': Icons.search, 'route': '/cek-ulang'},
  {'title': 'Profil Petugas', 'icon': Icons.person, 'route': '/profil-petugas'},
  {'title': 'Cek Tagihan', 'icon': Icons.receipt, 'route': '/cek-tagihan'},
  {'title': 'Logout', 'icon': Icons.logout, 'route': '/logout'},
];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blueAccent,
        title: Row(
          children: [
            Image.asset('assets/logo_tirta_perwira.png', height: 36),
            const SizedBox(width: 10),
            const Text("SMART PERUMDAM", style: TextStyle(color: Colors.white)),
          ],
        ),
      ),
      body: GridView.count(
        padding: const EdgeInsets.all(16),
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        children: menuItems.map((item) {
          return InkWell(
            onTap: () => Get.toNamed(item['route']),
            child: Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF00C6FF), Color(0xFF007BFF)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(item['icon'], size: 48, color: Colors.white),
                  const SizedBox(height: 8),
                  Text(item['title'], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
