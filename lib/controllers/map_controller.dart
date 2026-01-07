import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class MapController extends GetxController {
  GoogleMapController? mapController;

  /// loading map
  var isMapReady = false.obs;

  /// marker (SEDIKIT!)
  final RxSet<Marker> markers = <Marker>{}.obs;

  /// kamera awal → Purbalingga
  final CameraPosition initialCamera = const CameraPosition(
    target: LatLng(-7.3889, 109.3639), // Kabupaten Purbalingga
    zoom: 12,
  );

  /// dipanggil saat map siap
  void onMapCreated(GoogleMapController controller) {
    mapController = controller;
    _loadInitialMarker();
    isMapReady.value = true;
  }

  /// marker contoh (AMAN)
  void _loadInitialMarker() {
    markers.clear();

    markers.add(
      const Marker(
        markerId: MarkerId('purbalingga'),
        position: LatLng(-7.3889, 109.3639),
        infoWindow: InfoWindow(
          title: 'Kabupaten Purbalingga',
          snippet: 'Pusat Kota',
        ),
      ),
    );
  }

  /// zoom in
  void zoomIn() {
    mapController?.animateCamera(CameraUpdate.zoomIn());
  }

  /// zoom out
  void zoomOut() {
    mapController?.animateCamera(CameraUpdate.zoomOut());
  }
}
