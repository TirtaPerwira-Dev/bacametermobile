import 'package:flutter/material.dart';

import 'package:baca_meter_online/helpers/app_preference.dart';


class AppState extends ChangeNotifier {
  String namaUser = "";
  String serverUrl = "";

  Future<void> loadData() async {
    namaUser = await AppPreferences.getNamaUser() ?? "";
    serverUrl = await AppPreferences.getServerUrl() ?? "";
    notifyListeners();
  }

  void updateNamaUser(String value) {
    namaUser = value;
    AppPreferences.setNamaUser(value);
    notifyListeners();
  }

  void updateServerUrl(String value) {
    serverUrl = value;
    AppPreferences.setServerUrl(value);
    notifyListeners();
  }
}
