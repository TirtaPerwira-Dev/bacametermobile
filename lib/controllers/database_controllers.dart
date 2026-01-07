import 'package:get/get.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/master_model.dart';
import '../models/bacaan_model.dart';
import '../helpers/database_helper.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
class DatabaseController extends GetxController {
  // ✅ helper langsung diinisialisasi agar tidak null
  final DatabaseHelper _helper = DatabaseHelper();

  // 🟢 Observable list buat data pelanggan dan bacaan
  var masterList = <Master>[].obs;
  var bacaanList = <Bacaan>[].obs;
  var filteredList = <Master>[].obs; 
   var periodeList = <String>[].obs;

  // 🟢 Status loading
  var isLoading = false.obs;
// 🟢 Tambahan untuk filter
  var filterStatus = 'Semua'.obs; // Semua | Sudah | Belum
  var filterRayon = 'Semua Rayon'.obs;  // Semua atau nama rayon
  var filterPeriode = 'Semua Periode'.obs;
  // Getter database dari helper
  Future<Database> get database async {
    return await _helper.db;
  }

  // 🔹 Ambil semua pelanggan dari tabel master
  Future<List<Master>> getAllPelanggan() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('master');
    return maps.map((e) => Master.fromMap(e)).toList();
  }

  // 🔹 Ambil semua bacaan
  Future<List<Bacaan>> getAllBacaan() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('bacaan');
    return maps.map((e) => Bacaan.fromMap(e)).toList();
  }
Future<void> deleteAllMaster() async {
  try {
    final db = await database;
    await db.transaction((txn) async {
    await txn.delete('bacaan');
    await txn.delete('master');
  });
    masterList.clear();
    filteredList.clear();
    print("🗑 Semua data master & bacaan  dihapus");
  } catch (e) {
    print("❌ Error delete master: $e");
  }
}
  // 🔹 Ambil semua pelanggan dari tabel master (versi reaktif)
  Future<void> loadMaster() async {
    try {
      isLoading.value = true;
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query('master');
      masterList.value = maps.map((e) => Master.fromMap(e)).toList();
    } catch (e) {
      print("❌ Error load master: $e");
    } finally {
      isLoading.value = false;
    }
  }

  // 🔹 Ambil semua bacaan (versi reaktif)
  Future<void> loadBacaan() async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query('bacaan');
      bacaanList.value = maps.map((e) => Bacaan.fromMap(e)).toList();
    } catch (e) {
      print("❌ Error load bacaan: $e");
    }
  }

  // 🔹 Tambahkan bacaan baru
  Future<void> insertBacaan(Bacaan bacaan) async {
    try {
      final db = await database;
      await db.insert('bacaan', bacaan.toMap());
      await  getPelangganWithStatus(); //loadBacaan(); // reload data
    } catch (e) {
      print("❌ Error insert bacaan: $e");
    }
  }
  Future<void> insertMasterBulk(List<dynamic> data) async {
  final dbClient = await database;
  Batch batch = dbClient.batch();

  for (var item in data) {
    batch.insert(
      'master',
      {
        "nopel": item["nopel"],
        "nama": item["nama"],
        "alamat": item["alamat"],
        "lati": item["lat"],
        "longi": item["longi"],
        "alti": item["alti"],
        "rayon": item["rayon"],
        "status": item["status"],
        "lalu": item["lalu"]
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  await batch.commit(noResult: true);
}


  Future<void> getPelangganWithStatus() async {
 // final db = await database;
    try {
      isLoading.value = true;
      final db = await database;
     final List<Map<String, dynamic>> maps = await db.rawQuery('''
    SELECT p.*,
		p.status as statusPelanggan,
	CASE
    WHEN b._id IS NOT NULL THEN 1 
    ELSE 0 
  END AS statusBacaan
    FROM master p
    LEFT JOIN bacaan b 
      ON p._id = b._id
  ''');
   isLoading.value = false;
  print("📊 Total pelanggan: ${masterList.length}");
//final db = await DatabaseHelper().database;
   masterList.value = maps.map((e) => Master.fromMap(e)).toList();
      filteredList.value = List.from(masterList);
      } 
      catch (e) {
    print('❌ Error load master: $e');
    
    isLoading.value = false;
    
  }
}// ✅ Fungsi filter pelanggan
  void filterPelanggan(String query) {
    if (query.isEmpty) {
      filteredList.value = masterList;
    } else {
      filteredList.value = masterList.where((pelanggan) {
        final nama = pelanggan.nama.toLowerCase();
        final nopel = pelanggan.nopel.toLowerCase();
        final alamat = pelanggan.alamat.toLowerCase();
        return nama.contains(query.toLowerCase()) ||
               nopel.contains(query.toLowerCase()) ||
               alamat.contains(query.toLowerCase());
      }).toList();
    }
  }
void filterByNopel(String query) {
  if (query.isEmpty) {
    filteredList.assignAll(masterList);
  } else {
    filteredList.assignAll(masterList.where((p) {
      final nopel = p.nopel?.toLowerCase() ?? '';
      return nopel.contains(query.toLowerCase());
    }).toList());
  }
}
  Future<void> loadPeriodeList() async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> result = await db.rawQuery('''
        SELECT DISTINCT periode FROM bacaan ORDER BY periode DESC
      ''');

      // isi dropdown: Semua + data dari DB
      periodeList.value = ['Semua'];
      periodeList.addAll(result.map((row) => row['periode'].toString()));
    } catch (e) {
      print("❌ Error load periode: $e");
      periodeList.value = ['Semua'];
    }
  }
void applyFilter() {
  // mulai dari masterList
  List<Master> list = List.from(masterList);

  // 🔹 Filter status
  if (filterStatus.value == 'Sudah dibaca') {
    list = list.where((item) => item.statusBacaan == true).toList();
  } else if (filterStatus.value == 'Belum dibaca') {
    list = list.where((item) => item.statusBacaan == false).toList();
  }

  // 🔹 Filter rayon
  if (filterRayon.value != 'Semua Rayon') {
    list = list.where((item) => item.rayon == filterRayon.value).toList();
  }

  // 🔹 Filter periode
  if (filterPeriode.value != 'Semua Periode') {
    list = list.where((item) => item.periode == filterPeriode.value).toList();
  }

  // 🔹 Update hasil ke RxList agar Obx tahu dan UI refresh
  filteredList.assignAll(list);

  // (opsional) log buat debug
  print("Filter applied -> Status: ${filterStatus.value}, Rayon: ${filterRayon.value}, Periode: ${filterPeriode.value}");
  print("Filtered total: ${filteredList.length}");
}
Future<void> checkDatabaseExists() async {
  var dbPath = await getDatabasesPath();
  String fullPath = join(dbPath, "bacameter.db");

  bool exists = await databaseExists(fullPath);

  print("📌 Database path: $fullPath");
  print(exists ? "📦 Database EXIST ✔️" : "❌ Database TIDAK ADA");

  // jika mau lihat seluruh file dalam folder db
  Directory(dbPath).list().listen((file) {
    print(" - ${file.path}");
  });
}
Future<void> checkTables() async {
  final db = await database;

  var result = await db.rawQuery(
      "SELECT name FROM sqlite_master WHERE type='table'");

  print("\n📋 Daftar tabel di database:");
  for (var row in result) {
    print(" - ${row['name']}");
  }
}
Future<void> countRecords() async {
  final db = await database;

  int masterCount = Sqflite.firstIntValue(
      await db.rawQuery("SELECT COUNT(*) FROM master")) ?? 0;

  int bacaanCount = Sqflite.firstIntValue(
      await db.rawQuery("SELECT COUNT(*) FROM bacaan")) ?? 0;

  print("\n📊 Rekap data:");
  print(" - Master   : $masterCount record");
  print(" - Bacaan   : $bacaanCount record");
}
Future<void> exportDatabase() async {
  try {
    // 🔹 Permission Android < 11
    var storageStatus = await Permission.storage.request();

    // 🔹 Permission Android 11+
    var manageStatus = await Permission.manageExternalStorage.request();

    if (!storageStatus.isGranted && !manageStatus.isGranted) {
      Get.snackbar("Error", "Izin penyimpanan ditolak");
      return;
    }

    // 🔹 Ambil lokasi database
    String databasesPath = await getDatabasesPath();
    String dbPath = join(databasesPath, 'dbmeter.db');

    final dbFile = File(dbPath);
    if (!dbFile.existsSync()) {
      Get.snackbar("Error", "Database tidak ditemukan!");
      return;
    }

    // 🔹 Tentukan folder Download secara langsung
    final Directory downloadDir = Directory("/storage/emulated/0/Download");

    if (!downloadDir.existsSync()) {
      downloadDir.createSync(recursive: true);
    }

    // 🔹 Nama file export
    String exportPath = join(
      downloadDir.path,
      "dbmeter_export_${DateTime.now().millisecondsSinceEpoch}.db",
    );

    // 🔹 Copy file database
    await dbFile.copy(exportPath);

    Get.snackbar("Sukses", "Database berhasil diexport ke:\n$exportPath");

  } catch (e) {
    Get.snackbar("Error", "Gagal export: $e");
  }
}
Future<int> updateUploadedStatus(int id) async {
  return await _helper.updateUploadedStatus(id);
}
Future<void> updateBacaan(Bacaan bacaan) async {
  try {
    final db = await database;

    await db.update(
      'bacaan',
      bacaan.toMap(),
      where: '_id = ?',
      whereArgs: [bacaan.id],
    );

    // 🔄 refresh data setelah update
    await getPelangganWithStatus();
    await loadBacaan();

    print("✅ Bacaan berhasil diupdate: ID ${bacaan.id}");
  } catch (e) {
    print("❌ Error update bacaan: $e");
  }
}
}
