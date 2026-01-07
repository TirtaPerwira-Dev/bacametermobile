import 'package:shared_preferences/shared_preferences.dart';

class AppPreferences {
  static Future<void> setNamaUser(String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('namaUser', value);
  }

  static Future<String?> getNamaUser() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('namaUser');
  }

  static Future<void> setServerUrl(String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('serverUrl', value);
  }

  static Future<String?> getServerUrl() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('serverUrl');
  }
}
