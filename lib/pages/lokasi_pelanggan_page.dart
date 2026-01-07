import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';

import '../controllers/osm_map_controller.dart';
import '../controllers/database_controllers.dart';
import '../models/master_model.dart';

class LokasiPelangganPage extends StatefulWidget {
  const LokasiPelangganPage({super.key});

  @override
  State<LokasiPelangganPage> createState() => _LokasiPelangganPageState();
}

class _LokasiPelangganPageState extends State<LokasiPelangganPage> {
  final OsmMapController mapC = Get.put(OsmMapController());
  final DatabaseController dbC = Get.put(DatabaseController());

  final RxDouble radiusKm = 5.0.obs;
  final RxBool showCustomers = true.obs;

  String searchText = '';
  bool showSearchResult = false;

  @override
  void initState() {
    super.initState();

    dbC.loadMaster().then((_) {
      if (showCustomers.value) {
        _updateCustomerMarkers();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Peta Pelanggan - Purbalingga"),
        actions: [
          IconButton(
            icon: const Icon(Icons.my_location),
            tooltip: "Pindah ke Center",
            onPressed: mapC.goToCenter,
          ),
          IconButton(
            icon: const Icon(Icons.gps_fixed),
            tooltip: "Lokasi Saat Ini",
            onPressed: () async {
              await mapC.goToCurrentLocation();
              _updateCustomerMarkers();
            },
          ),
          Obx(() => IconButton(
                icon: Icon(
                  showCustomers.value
                      ? Icons.visibility
                      : Icons.visibility_off,
                ),
                tooltip: showCustomers.value
                    ? "Sembunyikan Marker Pelanggan"
                    : "Tampilkan Marker Pelanggan",
                onPressed: () {
                  showCustomers.value = !showCustomers.value;
                  _updateCustomerMarkers();
                },
              )),
        ],
      ),
      body: Column(
        children: [
          // 🔍 SEARCH PELANGGAN
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              decoration: InputDecoration(
                hintText: "Cari NOPel / Nama",
                prefixIcon: const Icon(Icons.search),
                suffixIcon: searchText.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          setState(() {
                            searchText = '';
                            showSearchResult = false;
                          });
                        },
                      )
                    : null,
                border: const OutlineInputBorder(),
                isDense: true,
              ),
              onChanged: (val) {
                setState(() {
                  searchText = val;
                  showSearchResult = val.isNotEmpty;
                });
              },
            ),
          ),

          // 📋 LIST HASIL SEARCH
          if (showSearchResult)
            SizedBox(
              height: 220,
              child: Obx(() {
                final results = dbC.masterList.where((pel) {
                  final q = searchText.toLowerCase();
                  return pel.nopel.contains(q) ||
                      pel.nama.toLowerCase().contains(q);
                }).toList();

                if (results.isEmpty) {
                  return const Center(
                      child: Text("Data tidak ditemukan"));
                }

                return ListView.builder(
                  itemCount: results.length,
                  itemBuilder: (context, index) {
                    final pel = results[index];

                    return ListTile(
                      dense: true,
                      leading:
                          const Icon(Icons.person_pin_circle),
                      title: Text(
                          "${pel.nopel} - ${pel.nama}"),
                      onTap: () {
                        setState(() {
                          searchText = '';
                          showSearchResult = false;
                        });

                        if (pel.lati != null &&
                            pel.longi != null) {
                          final target =
                              LatLng(pel.lati!, pel.longi!);

                          mapC.mapController.move(
                              target, 16);

                          mapC.addCustomerMarker(
                            pel.lati!,
                            pel.longi!,
                            label:
                                "${pel.nama} | ${pel.nopel}",
                            sudahDibaca:
                                pel.statusBacaan,
                          );
                        }
                      },
                    );
                  },
                );
              }),
            ),

          // 🎚 RADIUS SLIDER
          Obx(() => Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  children: [
                    const Text("Radius: "),
                    Expanded(
                      child: Slider(
                        min: 1,
                        max: 20,
                        divisions: 19,
                        value: radiusKm.value,
                        label:
                            "${radiusKm.value.toInt()} km",
                        onChanged: (val) {
                          radiusKm.value = val;
                          _updateCustomerMarkers();
                        },
                      ),
                    ),
                    Text(
                        "${radiusKm.value.toInt()} km"),
                  ],
                ),
              )),

          // 🗺 MAP
          Expanded(
            child: FlutterMap(
              mapController: mapC.mapController,
              options: MapOptions(
                initialCenter:
                    mapC.purbalinggaCenter,
                initialZoom: 12,
                interactionOptions:
                    const InteractionOptions(
                  flags: InteractiveFlag.all,
                ),
              ),
              children: [
                TileLayer(
                  urlTemplate:
                      'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName:
                      'com.bacameter.app',
                ),
                Obx(() => MarkerLayer(
                      markers:
                          mapC.markers.toList(),
                    )),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FloatingActionButton(
            heroTag: "add_marker",
            child: const Icon(Icons.add),
            tooltip: "Tambah Marker Manual",
            onPressed: () {
              mapC.addCustomerMarker(
                -7.3889 + 0.01,
                109.3639 + 0.01,
                label: "Contoh",
              );
            },
          ),
          const SizedBox(height: 10),
          FloatingActionButton(
            heroTag: "current_location",
            child: const Icon(Icons.gps_fixed),
            tooltip: "Lokasi Saat Ini",
            onPressed: mapC.goToCurrentLocation,
          ),
        ],
      ),
    );
  }

  /// 🔄 Update marker pelanggan sesuai radius
  void _updateCustomerMarkers() {
    if (!showCustomers.value ||
        dbC.masterList.isEmpty) return;

    mapC.markers.removeWhere((m) =>
        mapC.currentLocation == null ||
        (m.point.latitude !=
                mapC.currentLocation!.latitude &&
            m.point.longitude !=
                mapC.currentLocation!.longitude));

    final center =
        mapC.currentLocation ??
            mapC.purbalinggaCenter;

    for (Master pel in dbC.masterList) {
      if (pel.lati == null ||
          pel.longi == null) continue;

      double distance =
          Geolocator.distanceBetween(
        center.latitude,
        center.longitude,
        pel.lati!,
        pel.longi!,
      );

      if (distance <= radiusKm.value * 1000) {
        mapC.addCustomerMarker(
          pel.lati!,
          pel.longi!,
          label:
              "${pel.nama} | ${pel.nopel}",
          sudahDibaca:
              pel.statusBacaan,
        );
      }
    }
  }
}
