import 'dart:io';
import 'package:baca_meter_online/helpers/app_preference.dart';
import 'package:get/get.dart';
import 'package:path/path.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../controllers/database_controllers.dart';
import '../models/bacaan_model.dart';
import 'package:http/http.dart' as http;

class HasilBacaanController extends GetxController {
  final DatabaseController db = Get.find<DatabaseController>();

  RxList<Bacaan> listBacaan = <Bacaan>[].obs;
  RxBool isLoading = false.obs;
  RxBool isUploading = false.obs;
  String namaPetugas = "";
  String baseUrl = "";
int  uploadingId = -1;

 // RxList<Bacaan> listBacaan = <Bacaan>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadBacaan();
  }

  Future<void> loadBacaan() async {
    isLoading.value = true;
    listBacaan.value = await db.getAllBacaan();
    isLoading.value = false;
  }

  /// -------------------------------------------------
  /// UPLOAD TUNGGAL (MATCHING DENGAN API)
  /// -------------------------------------------------
  /// 
  Future<String> getBaseUrl() async {
  namaPetugas = await AppPreferences.getNamaUser() ?? "";
    baseUrl = await AppPreferences.getServerUrl() ?? "";
    return baseUrl;
}

  Future<bool> uploadSingle(Bacaan data) async {
    try {
       String baseUrl = await getBaseUrl();   // <-- ambil dari SharedPreferences
    var url = Uri.parse("http://$baseUrl/pis.billing.webapi/api/bacaan/upload");

 

      var request = http.MultipartRequest("POST", url);

      // SESUAI API
      request.fields['nopel'] = data.nopel!;
      request.fields['nama'] = data.nama!;
      request.fields['alamat'] = data.alamat!;
      request.fields['tglbaca'] = data.tglbaca!;
      request.fields['lati'] = data.lati.toString();
      request.fields['longi'] = data.longi.toString();
      request.fields['alti'] = data.alti.toString();
      request.fields['time'] = data.time.toString();



      request.fields['lalu'] = data.lalu.toString();
      request.fields['ini'] = data.ini.toString();
      request.fields['periode'] = data.periode!;
      request.fields['waktu'] = data.waktu!;
      request.fields['status'] = data.status?.toString() ?? "NORMAL";
      request.fields['ket'] = data.ket ?? "";
      request.fields['cater'] = data.cater!;
      request.fields['rayon'] = data.rayon!;

      // FOTO
      if (data.photopath != null && File(data.photopath!).existsSync()) {
        request.files.add(
          await http.MultipartFile.fromPath(
            "foto",
            data.photopath!,
            filename: "${data.nopel}.jpg",
          ),
        );
      }

      var response = await request.send();

      if (response.statusCode == 200) {
        await db.updateUploadedStatus(data.id);
        return true;
      } else {
        print("❌ Upload gagal: ${response.statusCode}");
        return false;
      }
    } catch (e) {
      print("❌ Error upload: $e");
      return false;
    }
  }

  /// -------------------------------------------------
  /// UPLOAD SEMUA DATA
  /// -------------------------------------------------
  Future<void> uploadAll() async {
    isUploading.value = true;

    final pending = listBacaan.where((e) => e.isUploaded == 0).toList();

    for (var item in pending) {
      await uploadSingle(item);
    }

    await loadBacaan();
    isUploading.value = false;

    Get.snackbar("Sukses", "Semua data berhasil diupload");
  }
   // ===============================
  // UPDATE BACaan
  // ===============================
  Future<bool> updateBacaan(Bacaan b) async {
    try {
      await db.updateBacaan(b);
      await loadBacaan(); // refresh list
      return true;
    } catch (e) {
      print("❌ update gagal: $e");
      return false;
    }
  }
}
