import 'dart:convert';
import 'package:http/http.dart' as http;
import '../controllers/auth_services.dart';
import '../models/cek_tagihan_response.dart';
import '../helpers/app_preference.dart';

class CekTagihanService {

  static Future<String> _getBaseUrl() async {
    final url = await AppPreferences.getServerUrl();
    if (url == null || url.isEmpty) {
      throw Exception('Base URL belum diset');
    }
    if (url.startsWith('http')) return url;
    return 'http://$url';
  }

  /// PUBLIC METHOD
  static Future<CekTagihanResponse> cekTagihan(String nolangg) async {
    try {
      return await _request(nolangg);
    } catch (e) {
      // 🔥 TOKEN EXPIRED → REFRESH & RETRY SEKALI
      if (e.toString().contains('401')) {
        AuthService.clearToken();
        return await _request(nolangg);
      }
      rethrow;
    }
  }

  /// PRIVATE REQUEST
  static Future<CekTagihanResponse> _request(String nolangg) async {
    final token = await AuthService.getToken();
    final baseUrl = await _getBaseUrl();

    final response = await http.get(
      Uri.parse(
        '$baseUrl/Pis.Billing.WebApi/api/data/inquiryAll?Nolangg=$nolangg',
      ),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
    );

    

    if (response.statusCode == 200) {
      final jsonMap = jsonDecode(response.body);
      return CekTagihanResponse.fromJson(jsonMap);
    }

    if (response.statusCode == 401) {
      throw Exception('401');
    }

    throw Exception(
      'Gagal cek tagihan (${response.statusCode})',
    );
  }
}
