import 'package:baca_meter_online/helpers/app_preference.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class AuthService {
  static String? _token;

  /// Ambil base URL dari SharedPreferences
  static Future<String> _getBaseUrl() async {
    final url = await AppPreferences.getServerUrl();
    if (url == null || url.isEmpty) {
      throw Exception('Base URL belum diset');
    }
    return url;
  }

  /// Ambil token (cache jika masih ada)
  static Future<String> getToken() async {
    if (_token != null) return _token!;

    final baseUrl = await _getBaseUrl();

    final response = await http.post(
      Uri.parse('http://$baseUrl/Pis.Billing.WebApi/token'),
      headers: {
        'Content-Type': 'application/x-www-form-urlencoded',
      },
      body: {
        'grant_type': 'password',
        'username': 'syariah',
        'password': 'indonesia',
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      _token = data['access_token'];
      return _token!;
    } else {
      throw Exception(
        'Gagal mengambil token (${response.statusCode})',
      );
    }
  }

  /// Paksa refresh token (misal 401)
  static void clearToken() {
    _token = null;
  }
}
