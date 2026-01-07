import 'package:baca_meter_online/controllers/hasil_bacaan_controller.dart';
import 'package:baca_meter_online/providers/app_start.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'pages/login_page.dart';
import 'pages/dashboard_page.dart';
import 'pages/baca_meter_baru_page.dart';
import 'pages/riwayat_bacaan_page.dart';
import 'pages/lokasi_pelanggan_page.dart';
import 'pages/singkronisasi_data_page.dart';
import 'pages/cek_ulang_page.dart';
import 'pages/profil_petugas_page.dart';
import 'pages/cek_tagihan_page.dart';
import 'pages/status_pelanggan_page.dart';
import 'pages/logout_page.dart';
import 'pages/bacameter_page.dart';
import 'pages/detail_bacameter_page.dart';
import 'pages/hasil_bacaan_page.dart';
import '../controllers/database_controllers.dart';
import '../controllers/map_controller.dart';

void main() {
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
   
    GetMaterialApp(
  debugShowCheckedModeBanner: false,
);

    debugPrint('🔥 Flutter Error: ${details.exception}');
    debugPrint('📍 Stack trace: ${details.stack}');
  };
   Get.put(AppState());
   Get.put(DatabaseController());
  //   Get.put(MapController());
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      initialBinding: BindingsBuilder(() {
        Get.put(HasilBacaanController(), permanent: true);
      }),
      title: 'SMART PERUMDAM TIRTA PERWIRA',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const LoginPage(), // halaman awal
      getPages: [
        GetPage(name: '/login', page: () => const LoginPage()),
        GetPage(name: '/dashboard', page: () => const DashboardPage()),
         GetPage(name: '/baca-meter-baru', page: () => const BacaMeterBaruPage()),
        GetPage(name: '/hasil-bacaan', page: () => const HasilBacaanPage()),
        GetPage(name: '/lokasi-pelanggan', page: () =>  LokasiPelangganPage()),
        GetPage(name: '/sinkronisasi-data', page: () => const SinkronisasiDataPage()),
        GetPage(name: '/cek-ulang', page: () => const CekUlangPage()),
        GetPage(name: '/profil-petugas', page: () => const ProfilPetugasPage()),
        GetPage(name: '/cek-tagihan', page: () =>  CekTagihanPage()),
        GetPage(name: '/status-pelanggan', page: () => const StatusPelangganPage()),
        GetPage(name: '/logout', page: () => const LogoutPage()),
         GetPage(name: '/bacameter', page: () => const BacaMeterPage()),
        GetPage(name: '/detailBacaMeter', page: () => const DetailBacaMeterPage()),
      ],
    );
    FlutterError.onError = (FlutterErrorDetails details) {
 
};

  }
}
