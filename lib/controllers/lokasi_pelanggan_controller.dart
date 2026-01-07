import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import '../controllers/database_controllers.dart';
import 'package:flutter/material.dart';

class LokasiPelangganController extends GetxController {
  final DatabaseController db = Get.find();

  // 🗺️ Map controller
  GoogleMapController? mapController;

  // 📍 Marker pelanggan
  var markers = <Marker>{}.obs;

  // 📌 Lokasi cater
  var currentPosition = Rxn<Position>();

  // 🔄 Loading
  var isLoading = false.obs;

  // 🔍 Filter
  var selectedRayon = 'Semua Rayon'.obs;
  var searchQuery = ''.obs;

  // 📏 Radius
  var radiusMeter = 1000.0.obs;

  @override
  void onInit() {
    super.onInit();
    initMap();
  }

  Future<void> initMap() async {
    await getCurrentLocation();
    await loadMarkerPelanggan();
  }

  // =============================
  // 📍 LOKASI CATER
  // =============================
  Future<void> getCurrentLocation() async {
    isLoading.value = true;

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      permission = await Geolocator.requestPermission();
    }

    currentPosition.value = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    isLoading.value = false;
  }

  // =============================
  // 📌 LOAD MARKER PELANGGAN
  // =============================
  Future<void> loadMarkerPelanggan() async {
    final data = db.filteredList.isNotEmpty
        ? db.filteredList
        : db.masterList;

    Set<Marker> result = {};

    for (var p in data) {
      if (p.lati == null || p.longi == null) continue;

      // 🔴🟢 Status warna marker
      BitmapDescriptor icon = p.statusBacaan == true
          ? BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen)
          : BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed);

      result.add(
        Marker(
          markerId: MarkerId(p.nopel),
          position: LatLng(p.lati!.toDouble(), p.longi!.toDouble()),
          icon: icon,
          infoWindow: InfoWindow(
            title: '${p.nopel} - ${p.nama}',
            snippet: p.alamat,
          ),
        ),
      );
    }

    markers.assignAll(result);
  }

  // =============================
  // 🔍 FILTER
  // =============================
  void applyFilter() {
    db.applyFilter();
    loadMarkerPelanggan();
  }

  void setRayon(String rayon) {
    selectedRayon.value = rayon;
    db.filterRayon.value = rayon;
    applyFilter();
  }

  void search(String query) {
    searchQuery.value = query;
    db.filterByNopel(query);
    loadMarkerPelanggan();
  }

  // =============================
  // 📏 RADIUS SEKITAR
  // =============================
  void filterRadius(double meter) {
    if (currentPosition.value == null) return;

    final pos = currentPosition.value!;
    final list = db.masterList.where((p) {
      final d = Geolocator.distanceBetween(
        pos.latitude,
        pos.longitude,
        p.lati!.toDouble(),
        p.longi!.toDouble(),
      );
      return d <= meter;
    }).toList();

    db.filteredList.assignAll(list);
    loadMarkerPelanggan();
  }

  // =============================
  // 🎯 FOCUS KE LOKASI CATER
  // =============================
  void focusToCurrent() {
    if (currentPosition.value == null || mapController == null) return;

    mapController!.animateCamera(
      CameraUpdate.newLatLngZoom(
        LatLng(
          currentPosition.value!.latitude,
          currentPosition.value!.longitude,
        ),
        16,
      ),
    );
  }
}
