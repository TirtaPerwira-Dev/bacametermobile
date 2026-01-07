import 'package:get/get.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

class OsmMapController extends GetxController {
  final mapController = MapController();
  final purbalinggaCenter = LatLng(-7.3889, 109.3639);

  final markers = <Marker>[].obs;
  LatLng? currentLocation;

  // Tambah marker pelanggan
  void addCustomerMarker(double lat, double lng,
      {String? label, bool sudahDibaca = false}) {
    markers.add(
      Marker(
        point: LatLng(lat, lng),
        width: 120,
        height: 40,
        child: Tooltip(
          message: label ?? "Pelanggan",
          child: Icon(
            Icons.location_pin,
            color: sudahDibaca ? Colors.green : Colors.red,
            size: 40,
          ),
          
        ),
      ),
    );
  }

  // Pindah ke center
  void goToCenter() {
    mapController.move(purbalinggaCenter, 12);
  }

  // Lokasi device sekarang
  Future<void> goToCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      Get.snackbar("GPS Disabled", "Aktifkan GPS terlebih dahulu");
      return;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        Get.snackbar("Permission Denied", "Tidak ada izin lokasi");
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      Get.snackbar("Permission Denied Forever",
          "Buka settings untuk mengizinkan lokasi");
      return;
    }

    Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high);

    currentLocation = LatLng(position.latitude, position.longitude);
    mapController.move(currentLocation!, 16);

    // Marker device
    addCustomerMarker(currentLocation!.latitude, currentLocation!.longitude,
        label: "Lokasi Anda", sudahDibaca: true);
  }
}
